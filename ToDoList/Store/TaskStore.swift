import Foundation

final class TaskStore: ObservableObject {
    @Published private(set) var tasks: [Task]

    private let calendar: Calendar

    init(calendar: Calendar = .current, seedSampleData: Bool = true) {
        self.calendar = calendar
        self.tasks = seedSampleData ? Task.samples(calendar: calendar) : []
    }

    func tasks(for date: Date) -> [Task] {
        tasks
            .filter { calendar.isDate($0.date, inSameDayAs: date) }
            .sorted { taskSort(lhs: $0, rhs: $1) }
    }

    func progress(for date: Date) -> Double? {
        let dayTasks = tasks(for: date)
        guard dayTasks.isEmpty == false else { return nil }
        let completedCount = dayTasks.filter(\.isCompleted).count
        return Double(completedCount) / Double(dayTasks.count)
    }

    func completionSummary(for date: Date) -> (completed: Int, total: Int) {
        let dayTasks = tasks(for: date)
        return (dayTasks.filter(\.isCompleted).count, dayTasks.count)
    }

    func addTask(title: String, note: String, date: Date) {
        let normalizedDate = calendar.startOfDay(for: date)
        let task = Task(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            date: normalizedDate,
            createdAt: .now
        )
        tasks.append(task)
        tasks.sort { taskSort(lhs: $0, rhs: $1) }
    }

    func updateTask(id: UUID, title: String, note: String, date: Date) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        tasks[index].note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        tasks[index].date = calendar.startOfDay(for: date)
        tasks.sort { taskSort(lhs: $0, rhs: $1) }
    }

    func deleteTask(id: UUID) {
        tasks.removeAll { $0.id == id }
    }

    func toggleCompletion(id: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].isCompleted.toggle()
    }

    func monthMetadata(for month: Date) -> [Date: DayProgress] {
        var result: [Date: DayProgress] = [:]
        let grouped = Dictionary(grouping: tasks) { task in
            calendar.startOfDay(for: task.date)
        }

        for (day, dayTasks) in grouped {
            guard calendar.isDate(day, equalTo: month, toGranularity: .month) else { continue }
            let completed = dayTasks.filter(\.isCompleted).count
            result[day] = DayProgress(completed: completed, total: dayTasks.count)
        }

        return result
    }

    struct DayProgress {
        let completed: Int
        let total: Int

        var ratio: Double {
            guard total > 0 else { return 0 }
            return Double(completed) / Double(total)
        }
    }

    private func taskSort(lhs: Task, rhs: Task) -> Bool {
        if lhs.isCompleted != rhs.isCompleted {
            return rhs.isCompleted
        }
        if lhs.date != rhs.date {
            return lhs.date < rhs.date
        }
        return lhs.createdAt < rhs.createdAt
    }
}

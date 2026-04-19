import SwiftUI

struct CalendarView: View {
    @EnvironmentObject private var store: TaskStore

    @State private var displayedMonth = Calendar.current.startOfMonth(for: .now)
    @State private var selectedDate = Calendar.current.startOfDay(for: .now)

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 7)

    private var monthTitle: String {
        displayedMonth.formatted(.dateTime.year().month(.wide))
    }

    private var monthDays: [Date?] {
        calendar.daysGrid(for: displayedMonth)
    }

    private var selectedTasks: [Task] {
        store.tasks(for: selectedDate)
    }

    private var selectedSummary: (completed: Int, total: Int) {
        store.completionSummary(for: selectedDate)
    }

    private var monthMetadata: [Date: TaskStore.DayProgress] {
        store.monthMetadata(for: displayedMonth)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        headerCard
                        monthGridCard
                        detailCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 120)
                }
            }
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var headerCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Monthly Mood 🌼")
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundStyle(AppTheme.textSecondary)
                        Text(monthTitle)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.textPrimary)
                    }
                    Spacer()
                    Text("📆")
                        .font(.system(size: 40))
                }

                Text("每一天会按完成比例呈现不同深浅，轻轻点一下就能查看那天的任务状态。")
                    .font(.system(size: 17, weight: .regular, design: .rounded))
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
    }

    private var monthGridCard: some View {
        GlassCard {
            VStack(spacing: 16) {
                HStack {
                    Button {
                        shiftMonth(by: -1)
                    } label: {
                        monthChevron(systemName: "chevron.left")
                    }

                    Spacer()

                    Text(monthTitle)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)

                    Spacer()

                    Button {
                        shiftMonth(by: 1)
                    } label: {
                        monthChevron(systemName: "chevron.right")
                    }
                }

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(calendar.orderedVeryShortWeekdaySymbols, id: \.self) { symbol in
                        Text(symbol)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.textSecondary)
                            .frame(maxWidth: .infinity)
                    }

                    ForEach(Array(monthDays.enumerated()), id: \.offset) { _, day in
                        if let date = day {
                            CalendarDayCell(
                                date: date,
                                isToday: calendar.isDateInToday(date),
                                isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                                progress: monthMetadata[calendar.startOfDay(for: date)]
                            )
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    selectedDate = date
                                }
                            }
                        } else {
                            Color.clear
                                .frame(height: 64)
                        }
                    }
                }
            }
        }
    }

    private var detailCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(selectedDate, format: .dateTime.month(.wide).day().weekday(.wide))
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.textPrimary)
                        Text(summaryLine)
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundStyle(AppTheme.textSecondary)
                    }

                    Spacer()

                    Text(emojiForSelection)
                        .font(.system(size: 34))
                }

                if selectedTasks.isEmpty {
                    Text("这一天还没有安排任务，留一点空白也很好。")
                        .font(.system(size: 17, weight: .regular, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                        .padding(.top, 6)
                } else {
                    VStack(spacing: 10) {
                        ForEach(selectedTasks.prefix(4)) { task in
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(task.isCompleted ? AppTheme.mint : AppTheme.peach)
                                    .frame(width: 10, height: 10)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(task.title)
                                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                                        .foregroundStyle(AppTheme.textPrimary)
                                        .strikethrough(task.isCompleted, color: AppTheme.textSecondary)

                                    if task.note.isEmpty == false {
                                        Text(task.note)
                                            .font(.system(size: 12, weight: .medium, design: .rounded))
                                            .foregroundStyle(AppTheme.textSecondary)
                                            .lineLimit(1)
                                    }
                                }

                                Spacer()
                            }
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color.white.opacity(0.34))
                            )
                        }

                        if selectedTasks.count > 4 {
                            Text("还有 \(selectedTasks.count - 4) 条任务未展开")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(AppTheme.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 4)
                        }
                    }
                }
            }
        }
    }

    private var summaryLine: String {
        guard selectedSummary.total > 0 else { return "No tasks · 0%" }
        let ratio = Double(selectedSummary.completed) / Double(selectedSummary.total)
        return "\(selectedSummary.completed)/\(selectedSummary.total) completed · \(ratio.formatted(.percent.precision(.fractionLength(0))))"
    }

    private var emojiForSelection: String {
        guard selectedSummary.total > 0 else { return "🌿" }
        if selectedSummary.completed == selectedSummary.total {
            return "✨"
        }
        if selectedSummary.completed == 0 {
            return "🌤️"
        }
        return "🫧"
    }

    private func shiftMonth(by value: Int) {
        guard let newMonth = calendar.date(byAdding: .month, value: value, to: displayedMonth) else { return }
        displayedMonth = calendar.startOfMonth(for: newMonth)

        if calendar.isDate(selectedDate, equalTo: displayedMonth, toGranularity: .month) == false {
            selectedDate = displayedMonth
        }
    }

    private func monthChevron(systemName: String) -> some View {
        Image(systemName: systemName)
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(AppTheme.textPrimary)
            .frame(width: 34, height: 34)
            .background(
                Circle()
                    .fill(Color.white.opacity(0.42))
            )
    }
}

private extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        let components = dateComponents([.year, .month], from: date)
        return self.date(from: components) ?? startOfDay(for: date)
    }

    func daysGrid(for month: Date) -> [Date?] {
        guard
            let monthInterval = dateInterval(of: .month, for: month),
            let firstWeek = dateInterval(of: .weekOfMonth, for: monthInterval.start),
            let lastMoment = date(byAdding: .day, value: -1, to: monthInterval.end),
            let lastWeek = dateInterval(of: .weekOfMonth, for: lastMoment)
        else {
            return []
        }

        let visibleRange = DateInterval(start: firstWeek.start, end: lastWeek.end)
        var days: [Date?] = []
        var cursor = visibleRange.start

        while cursor < visibleRange.end {
            if isDate(cursor, equalTo: month, toGranularity: .month) {
                days.append(startOfDay(for: cursor))
            } else {
                days.append(nil)
            }

            guard let next = date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }

        return days
    }

    var orderedVeryShortWeekdaySymbols: [String] {
        let symbols = veryShortStandaloneWeekdaySymbols
        guard firstWeekday > 1 else { return symbols }
        let startIndex = firstWeekday - 1
        let reordered = Array(symbols[startIndex...]) + Array(symbols[..<startIndex])
        return reordered
    }
}

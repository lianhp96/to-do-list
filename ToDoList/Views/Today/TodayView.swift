import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var store: TaskStore
    @State private var isPresentingAddSheet = false
    @State private var editingTask: Task?

    private let today = Calendar.current.startOfDay(for: .now)

    private var tasks: [Task] {
        store.tasks(for: today)
    }

    private var summary: (completed: Int, total: Int) {
        store.completionSummary(for: today)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 18) {
                        heroCard
                        taskSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 120)
                }
            }
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(AppTheme.accent)
                    }
                    .accessibilityLabel("Add Task")
                }
            }
            .sheet(isPresented: $isPresentingAddSheet) {
                TaskEditorSheet(mode: .create(defaultDate: today))
                    .environmentObject(store)
            }
            .sheet(item: $editingTask) { task in
                TaskEditorSheet(mode: .edit(task))
                    .environmentObject(store)
            }
        }
    }

    private var heroCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(today, format: .dateTime.weekday(.wide).month(.abbreviated).day())
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundStyle(AppTheme.textSecondary)

                        Text("把今天过得轻一点，也漂亮一点 ☁️")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 8)

                    Text(summary.total == 0 ? "🌤️" : (summary.completed == summary.total ? "✨" : "🫧"))
                        .font(.system(size: 42))
                }

                HStack(spacing: 12) {
                    summaryBadge(title: "完成", value: "\(summary.completed)")
                    summaryBadge(title: "总数", value: "\(summary.total)")
                    summaryBadge(title: "进度", value: progressLabel)
                }
            }
        }
    }

    private var taskSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Today's List")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
                Spacer()
                Button("Add New") {
                    isPresentingAddSheet = true
                }
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.accent)
            }

            if tasks.isEmpty {
                emptyState
            } else {
                VStack(spacing: 12) {
                    ForEach(tasks) { task in
                        TaskRowView(
                            task: task,
                            onToggle: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                                    store.toggleCompletion(id: task.id)
                                }
                            },
                            onEdit: {
                                editingTask = task
                            },
                            onDelete: {
                                withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                                    store.deleteTask(id: task.id)
                                }
                            }
                        )
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        GlassCard {
            VStack(spacing: 14) {
                Text("📝")
                    .font(.system(size: 36))

                Text("今天还没有待办")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)

                Text("加一条轻巧的小任务开始今天吧。")
                    .font(.system(size: 17, weight: .regular, design: .rounded))
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)

                Button {
                    isPresentingAddSheet = true
                } label: {
                    Text("添加第一条任务")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(
                            Capsule(style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [AppTheme.accent, AppTheme.accentSoft],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                        .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
        }
    }

    private func summaryBadge(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.textSecondary)
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.36))
        )
    }

    private var progressLabel: String {
        guard summary.total > 0 else { return "0%" }
        let ratio = Double(summary.completed) / Double(summary.total)
        return ratio.formatted(.percent.precision(.fractionLength(0)))
    }
}

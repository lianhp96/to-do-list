import SwiftUI

struct TaskEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: TaskStore

    @State private var title: String
    @State private var note: String
    @State private var date: Date

    let mode: Mode

    init(mode: Mode) {
        self.mode = mode
        switch mode {
        case let .create(defaultDate):
            _title = State(initialValue: "")
            _note = State(initialValue: "")
            _date = State(initialValue: defaultDate)
        case let .edit(task):
            _title = State(initialValue: task.title)
            _note = State(initialValue: task.note)
            _date = State(initialValue: task.date)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text(mode.title)
                                    .font(.system(size: 26, weight: .bold, design: .rounded))
                                    .foregroundStyle(AppTheme.textPrimary)

                                VStack(alignment: .leading, spacing: 8) {
                                    fieldLabel("标题")
                                    TextField("例如：整理今天最重要的一件事", text: $title)
                                        .textInputAutocapitalization(.sentences)
                                        .padding(14)
                                        .background(
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .fill(Color.white.opacity(0.55))
                                        )
                                }

                                VStack(alignment: .leading, spacing: 8) {
                                    fieldLabel("备注")
                                    TextField("可以写一点提醒或补充说明", text: $note, axis: .vertical)
                                        .lineLimit(3...5)
                                        .padding(14)
                                        .background(
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .fill(Color.white.opacity(0.55))
                                        )
                                }

                                VStack(alignment: .leading, spacing: 8) {
                                    fieldLabel("日期")
                                    DatePicker(
                                        "任务日期",
                                        selection: $date,
                                        displayedComponents: .date
                                    )
                                    .datePickerStyle(.graphical)
                                    .labelsHidden()
                                    .padding(8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                                            .fill(Color.white.opacity(0.42))
                                    )
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle(mode.navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") {
                        save()
                    }
                    .fontWeight(.semibold)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func save() {
        switch mode {
        case .create:
            store.addTask(title: title, note: note, date: date)
        case let .edit(task):
            store.updateTask(id: task.id, title: title, note: note, date: date)
        }
        dismiss()
    }

    private func fieldLabel(_ label: String) -> some View {
        Text(label)
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundStyle(AppTheme.textSecondary)
    }
}

extension TaskEditorSheet {
    enum Mode {
        case create(defaultDate: Date)
        case edit(Task)

        var title: String {
            switch self {
            case .create:
                return "新建一条轻巧待办 ✍️"
            case .edit:
                return "调整一下任务细节"
            }
        }

        var navigationTitle: String {
            switch self {
            case .create:
                return "New Task"
            case .edit:
                return "Edit Task"
            }
        }
    }
}

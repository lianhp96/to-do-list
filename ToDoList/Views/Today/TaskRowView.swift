import SwiftUI

struct TaskRowView: View {
    let task: Task
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        GlassCard {
            HStack(alignment: .top, spacing: 14) {
                Button(action: onToggle) {
                    ZStack {
                        Circle()
                            .fill(task.isCompleted ? AppTheme.mint : Color.white.opacity(0.7))
                            .frame(width: 32, height: 32)

                        Image(systemName: task.isCompleted ? "checkmark" : "circle")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(task.isCompleted ? .white : AppTheme.accent)
                    }
                }
                .buttonStyle(.plain)

                Button(action: onEdit) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(task.title)
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                                .foregroundStyle(task.isCompleted ? AppTheme.textSecondary : AppTheme.textPrimary)
                                .strikethrough(task.isCompleted, color: AppTheme.textSecondary)

                            Spacer(minLength: 8)

                            Text(task.isCompleted ? "Done ✨" : "Open")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundStyle(task.isCompleted ? AppTheme.mint : AppTheme.accent)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill((task.isCompleted ? AppTheme.mint : AppTheme.accent).opacity(0.12))
                                )
                        }

                        if task.note.isEmpty == false {
                            Text(task.note)
                                .font(.system(size: 15, weight: .regular, design: .rounded))
                                .foregroundStyle(AppTheme.textSecondary)
                                .multilineTextAlignment(.leading)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)

                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.red.opacity(0.72))
                        .frame(width: 34, height: 34)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color.white.opacity(0.3))
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

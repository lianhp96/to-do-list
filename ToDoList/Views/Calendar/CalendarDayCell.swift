import SwiftUI

struct CalendarDayCell: View {
    let date: Date
    let isToday: Bool
    let isSelected: Bool
    let progress: TaskStore.DayProgress?

    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: 6) {
            Text("\(calendar.component(.day, from: date))")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(numberColor)

            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.55), lineWidth: 4)

                if let progress {
                    Circle()
                        .trim(from: 0, to: progress.ratio)
                        .stroke(
                            AngularGradient(
                                colors: [AppTheme.accent, AppTheme.mint],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 4, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                }
            }
            .frame(width: 22, height: 22)

            Text(statusEmoji)
                .font(.system(size: 10))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 64)
        .padding(.vertical, 6)
        .background(backgroundShape)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(borderColor, lineWidth: isSelected || isToday ? 1.5 : 0)
        )
        .shadow(color: isSelected ? AppTheme.shadow : .clear, radius: 10, x: 0, y: 8)
    }

    private var backgroundShape: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(backgroundColor)
    }

    private var backgroundColor: Color {
        if isSelected {
            return AppTheme.accent.opacity(0.24)
        }
        if let progress {
            return progressColor(progress.ratio)
        }
        return Color.white.opacity(0.26)
    }

    private var borderColor: Color {
        if isSelected {
            return AppTheme.accent
        }
        if isToday {
            return AppTheme.peach
        }
        return .clear
    }

    private var numberColor: Color {
        if isSelected {
            return AppTheme.textPrimary
        }
        return isToday ? AppTheme.accent : AppTheme.textPrimary
    }

    private var statusEmoji: String {
        guard let progress else { return "·" }
        if progress.total == 0 { return "·" }
        if progress.completed == progress.total { return "✨" }
        if progress.completed == 0 { return "🫧" }
        return "🌤️"
    }

    private func progressColor(_ ratio: Double) -> Color {
        switch ratio {
        case 1:
            return AppTheme.mint.opacity(0.32)
        case 0..<0.34:
            return AppTheme.peach.opacity(0.24)
        case 0.34..<0.67:
            return AppTheme.accentSoft.opacity(0.28)
        default:
            return AppTheme.mint.opacity(0.25)
        }
    }
}

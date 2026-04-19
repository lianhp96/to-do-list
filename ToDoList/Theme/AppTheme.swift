import SwiftUI

enum AppTheme {
    static let backgroundTop = Color(red: 0.98, green: 0.96, blue: 0.92)
    static let backgroundBottom = Color(red: 0.90, green: 0.95, blue: 1.0)
    static let cardTint = Color.white.opacity(0.55)
    static let accent = Color(red: 0.24, green: 0.56, blue: 0.96)
    static let accentSoft = Color(red: 0.56, green: 0.78, blue: 1.0)
    static let mint = Color(red: 0.36, green: 0.78, blue: 0.66)
    static let peach = Color(red: 1.0, green: 0.76, blue: 0.60)
    static let textPrimary = Color(red: 0.16, green: 0.20, blue: 0.29)
    static let textSecondary = Color(red: 0.38, green: 0.44, blue: 0.55)
    static let shadow = Color(red: 0.48, green: 0.60, blue: 0.78).opacity(0.18)
}

struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [AppTheme.backgroundTop, AppTheme.backgroundBottom],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(AppTheme.peach.opacity(0.32))
                .frame(width: 260, height: 260)
                .blur(radius: 24)
                .offset(x: 130, y: -280)

            Circle()
                .fill(AppTheme.accentSoft.opacity(0.35))
                .frame(width: 320, height: 320)
                .blur(radius: 36)
                .offset(x: -150, y: 240)
        }
        .ignoresSafeArea()
    }
}

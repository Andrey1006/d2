import SwiftUI

enum AppGradients {
    static let structure = LinearGradient(
        colors: [AppColors.deepBlue, AppColors.softBlue.opacity(0.85)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let budget = LinearGradient(
        colors: [AppColors.gold, AppColors.amber],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let cardSheen = LinearGradient(
        colors: [Color.white.opacity(0.55), Color.white.opacity(0.05)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

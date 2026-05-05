import SwiftUI

struct IBBCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.white.opacity(0.92))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(AppColors.borderSubtle, lineWidth: 1)
                    )
                    .shadow(color: AppColors.deepBlue.opacity(0.10), radius: 18, x: 0, y: 10)
            )
    }
}

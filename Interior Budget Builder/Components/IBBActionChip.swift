import SwiftUI

struct IBBActionChip: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Image(systemName: systemImage)
            Text(title)
                .font(.subheadline.weight(.semibold))
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(AppColors.deepBlue)
        .padding(.horizontal, 10)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.92))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(AppColors.borderSubtle, lineWidth: 1)
                )
        )
    }
}

struct IBBEqualHeightActionRow<Content: View>: View {
    var horizontalSpacing: CGFloat = 12
    @ViewBuilder let content: () -> Content

    var body: some View {
        Grid(horizontalSpacing: horizontalSpacing, verticalSpacing: 0) {
            GridRow(alignment: .center) {
                content()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

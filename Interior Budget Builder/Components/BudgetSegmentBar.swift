import SwiftUI

struct BudgetSegmentBar: View {
    let lines: [BudgetLine]

    private var total: Decimal {
        max(lines.reduce(0) { $0 + $1.effectiveAmount }, 1)
    }

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 2) {
                ForEach(lines) { line in
                    let share = (line.effectiveAmount as NSDecimalNumber).doubleValue / (total as NSDecimalNumber).doubleValue
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(line.category.chartColor)
                        .frame(width: max(geo.size.width * share - 2, 6))
                        .accessibilityLabel(Text(line.category.shortTitle))
                }
            }
            .animation(.spring(response: 0.55, dampingFraction: 0.86), value: lines)
        }
        .frame(height: 14)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(AppColors.borderSubtle, lineWidth: 1)
        )
    }
}

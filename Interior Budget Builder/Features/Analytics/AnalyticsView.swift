import SwiftUI

struct AnalyticsView: View {
    let project: RenovationProject

    private var total: Decimal {
        max(project.totalEffective, 1)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                IBBCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Load by category")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppColors.textSecondary)
                            Spacer()
                            Text("📊")
                        }
                        Text("Warmer tones usually feel “heavier” on the budget—compare shares against your cap.")
                            .font(.footnote)
                            .foregroundStyle(AppColors.textSecondary)
                    }
                }

                ForEach(project.lines) { line in
                    AnalyticsCategoryRow(line: line, total: total)
                }

                if let cap = project.targetBudget {
                    IBBCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Cap")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppColors.textSecondary)
                            HStack(alignment: .firstTextBaseline) {
                                MoneyText(value: cap)
                                    .font(.title3.weight(.bold))
                                    .foregroundStyle(AppColors.deepBlue)
                                Spacer()
                                StatusBadge(
                                    kind: BudgetStatusEvaluator.status(
                                        total: project.totalEffective,
                                        cap: cap
                                    )
                                )
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .scrollIndicators(.hidden)
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle("Analytics")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct AnalyticsCategoryRow: View {
    let line: BudgetLine
    let total: Decimal

    private var share: Double {
        let t = (total as NSDecimalNumber).doubleValue
        guard t > 0 else { return 0 }
        return (line.effectiveAmount as NSDecimalNumber).doubleValue / t
    }

    var body: some View {
        IBBCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("\(line.category.emoji) \(line.category.shortTitle)")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(AppColors.textPrimary)
                    Spacer()
                    MoneyText(value: line.effectiveAmount)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppColors.amber)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(AppColors.softBlue.opacity(0.12))
                        Capsule()
                            .fill(line.category.chartColor)
                            .frame(width: max(10, geo.size.width * share))
                            .animation(.spring(response: 0.55, dampingFraction: 0.86), value: share)
                    }
                }
                .frame(height: 12)

                Text("\(Int((share * 100).rounded()))% of project total")
                    .font(.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }
        }
    }
}

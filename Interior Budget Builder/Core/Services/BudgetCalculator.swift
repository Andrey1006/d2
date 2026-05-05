import Foundation

enum BudgetCalculator {
    static func recalculate(project: RenovationProject) -> [BudgetLine] {
        let area = max(project.areaSquareMeters, 1)
        var base = project.spaceType.baseCostPerSquareMeter * area
        base *= project.designStyle.multiplier
        base *= project.quality.multiplier
        base *= project.region.costMultiplier
        if project.includeRoughWorksBoost { base *= 1.06 }
        if project.oldFundBoost { base *= 1.08 }

        let total = Decimal(base).rounded(scale: 0, mode: .plain)

        let weights = BudgetCategory.allCases.map(\.defaultWeight)
        let weightSum = weights.reduce(0, +)
        guard weightSum > 0 else { return [] }

        var lines: [BudgetLine] = []
        var allocated = Decimal(0)
        let categories = BudgetCategory.allCases

        for (index, category) in categories.enumerated() {
            let isLast = index == categories.count - 1
            let share = category.defaultWeight / weightSum
            let amount: Decimal
            if isLast {
                amount = max(total - allocated, 0)
            } else {
                let raw = (total * Decimal(share)).rounded(scale: 0, mode: .plain)
                amount = max(raw, 0)
                allocated += amount
            }
            lines.append(BudgetLine(category: category, calculatedAmount: amount, manualAmount: nil))
        }

        return lines
    }
}

private extension Decimal {
    func rounded(scale: Int, mode: NSDecimalNumber.RoundingMode) -> Decimal {
        var value = self
        var result = Decimal()
        NSDecimalRound(&result, &value, scale, mode)
        return result
    }
}

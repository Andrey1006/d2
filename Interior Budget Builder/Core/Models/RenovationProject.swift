import Foundation

struct RenovationProject: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var areaSquareMeters: Double
    var spaceType: SpaceType
    var designStyle: DesignStyle
    var quality: QualityTier
    var targetBudget: Decimal?
    var lines: [BudgetLine]
    var notes: String
    var includeRoughWorksBoost: Bool
    var oldFundBoost: Bool
    var region: BudgetRegion
    var savedScenarios: [SavedBudgetScenario]
    var history: [BudgetHistoryEntry]

    var totalCalculated: Decimal {
        lines.reduce(0) { $0 + $1.calculatedAmount }
    }

    var totalEffective: Decimal {
        lines.reduce(0) { $0 + $1.effectiveAmount }
    }

    func line(for category: BudgetCategory) -> BudgetLine? {
        lines.first { $0.category == category }
    }

    mutating func applyRecalculatedLines(_ newLines: [BudgetLine]) {
        let map = Dictionary(uniqueKeysWithValues: lines.map { ($0.category, $0.manualAmount) })
        lines = newLines.map { incoming in
            var line = incoming
            line.manualAmount = map[incoming.category] ?? nil
            return line
        }
    }
}

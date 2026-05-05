import Foundation

struct SavedBudgetScenario: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var createdAt: Date
    var projectName: String
    var areaSquareMeters: Double
    var spaceType: SpaceType
    var designStyle: DesignStyle
    var quality: QualityTier
    var region: BudgetRegion
    var targetBudget: Decimal?
    var includeRoughWorksBoost: Bool
    var oldFundBoost: Bool
    var lines: [BudgetLine]

    var totalEffective: Decimal {
        lines.reduce(0) { $0 + $1.effectiveAmount }
    }

    static func snapshot(from project: RenovationProject, name: String) -> SavedBudgetScenario {
        SavedBudgetScenario(
            id: UUID(),
            name: name,
            createdAt: Date(),
            projectName: project.name,
            areaSquareMeters: project.areaSquareMeters,
            spaceType: project.spaceType,
            designStyle: project.designStyle,
            quality: project.quality,
            region: project.region,
            targetBudget: project.targetBudget,
            includeRoughWorksBoost: project.includeRoughWorksBoost,
            oldFundBoost: project.oldFundBoost,
            lines: project.lines
        )
    }
}

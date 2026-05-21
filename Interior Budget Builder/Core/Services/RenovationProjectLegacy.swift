import Foundation

struct RenovationProjectLegacy: Codable {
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

    func upgraded() -> RenovationProject {
        RenovationProject(
            id: id,
            name: name,
            areaSquareMeters: areaSquareMeters,
            spaceType: spaceType,
            designStyle: designStyle,
            quality: quality,
            targetBudget: targetBudget,
            lines: lines,
            notes: notes,
            includeRoughWorksBoost: includeRoughWorksBoost,
            oldFundBoost: oldFundBoost,
            region: .baseline,
            savedScenarios: [],
            history: [],
            phases: RenovationPhase.defaultPaymentSchedule()
        )
    }
}

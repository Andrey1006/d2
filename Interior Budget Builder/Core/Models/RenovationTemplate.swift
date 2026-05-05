import Foundation

struct RenovationTemplate: Identifiable, Equatable {
    var id: String
    var title: String
    var subtitle: String
    var suggestedProjectName: String
    var areaSquareMeters: Double
    var spaceType: SpaceType
    var designStyle: DesignStyle
    var quality: QualityTier
    var targetBudget: Decimal?
    var region: BudgetRegion
    var includeRoughWorksBoost: Bool
    var oldFundBoost: Bool
    var notesHint: String

    static let library: [RenovationTemplate] = [
        RenovationTemplate(
            id: "kitchen_refresh",
            title: "Kitchen: full refresh",
            subtitle: "Mid-size area, comfort tier, contemporary style",
            suggestedProjectName: "Kitchen refresh",
            areaSquareMeters: 12,
            spaceType: .kitchen,
            designStyle: .contemporary,
            quality: .comfort,
            targetBudget: 1_200_000,
            region: .largeCity,
            includeRoughWorksBoost: true,
            oldFundBoost: false,
            notesHint: "Template includes extra rough-in; verify MEP separately."
        ),
        RenovationTemplate(
            id: "bathroom_wet",
            title: "Bathroom: full replacement",
            subtitle: "MEP and finishes, higher surprise risk",
            suggestedProjectName: "Bathroom",
            areaSquareMeters: 5,
            spaceType: .bathroom,
            designStyle: .minimal,
            quality: .comfort,
            targetBudget: 900_000,
            region: .lowerCostRegion,
            includeRoughWorksBoost: true,
            oldFundBoost: true,
            notesHint: "Template enables old-building mode—expect more hidden work."
        ),
        RenovationTemplate(
            id: "whole_flat_standard",
            title: "Whole home: standard",
            subtitle: "Typical two-bedroom, non-premium materials",
            suggestedProjectName: "Apartment — standard",
            areaSquareMeters: 54,
            spaceType: .wholeApartment,
            designStyle: .scandinavian,
            quality: .standard,
            targetBudget: 4_500_000,
            region: .majorCity,
            includeRoughWorksBoost: false,
            oldFundBoost: false,
            notesHint: "Template starting point; adjust area and cap."
        ),
        RenovationTemplate(
            id: "living_premium",
            title: "Living room: premium finish",
            subtitle: "Focus on materials and lighting",
            suggestedProjectName: "Living room — premium",
            areaSquareMeters: 28,
            spaceType: .living,
            designStyle: .classic,
            quality: .premium,
            targetBudget: 3_200_000,
            region: .globalCityHighCost,
            includeRoughWorksBoost: false,
            oldFundBoost: false,
            notesHint: "Template weights finishes and lighting; specify appliances separately."
        ),
        RenovationTemplate(
            id: "home_office_fast",
            title: "Home office: quick project",
            subtitle: "Compact, emphasis on power and storage",
            suggestedProjectName: "Home office",
            areaSquareMeters: 10,
            spaceType: .homeOffice,
            designStyle: .minimal,
            quality: .standard,
            targetBudget: 550_000,
            region: .baseline,
            includeRoughWorksBoost: false,
            oldFundBoost: false,
            notesHint: "Template: confirm desk count and outlet needs."
        )
    ]
}

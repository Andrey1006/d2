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
    var phases: [RenovationPhase]

    enum CodingKeys: String, CodingKey {
        case id, name, createdAt, projectName, areaSquareMeters, spaceType, designStyle, quality, region
        case targetBudget, includeRoughWorksBoost, oldFundBoost, lines, phases
    }

    init(
        id: UUID,
        name: String,
        createdAt: Date,
        projectName: String,
        areaSquareMeters: Double,
        spaceType: SpaceType,
        designStyle: DesignStyle,
        quality: QualityTier,
        region: BudgetRegion,
        targetBudget: Decimal?,
        includeRoughWorksBoost: Bool,
        oldFundBoost: Bool,
        lines: [BudgetLine],
        phases: [RenovationPhase] = RenovationPhase.defaultPaymentSchedule()
    ) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.projectName = projectName
        self.areaSquareMeters = areaSquareMeters
        self.spaceType = spaceType
        self.designStyle = designStyle
        self.quality = quality
        self.region = region
        self.targetBudget = targetBudget
        self.includeRoughWorksBoost = includeRoughWorksBoost
        self.oldFundBoost = oldFundBoost
        self.lines = lines
        self.phases = phases
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        createdAt = try c.decode(Date.self, forKey: .createdAt)
        projectName = try c.decode(String.self, forKey: .projectName)
        areaSquareMeters = try c.decode(Double.self, forKey: .areaSquareMeters)
        spaceType = try c.decode(SpaceType.self, forKey: .spaceType)
        designStyle = try c.decode(DesignStyle.self, forKey: .designStyle)
        quality = try c.decode(QualityTier.self, forKey: .quality)
        region = try c.decode(BudgetRegion.self, forKey: .region)
        targetBudget = try c.decodeIfPresent(Decimal.self, forKey: .targetBudget)
        includeRoughWorksBoost = try c.decode(Bool.self, forKey: .includeRoughWorksBoost)
        oldFundBoost = try c.decode(Bool.self, forKey: .oldFundBoost)
        lines = try c.decode([BudgetLine].self, forKey: .lines)
        phases = try c.decodeIfPresent([RenovationPhase].self, forKey: .phases) ?? RenovationPhase.defaultPaymentSchedule()
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(createdAt, forKey: .createdAt)
        try c.encode(projectName, forKey: .projectName)
        try c.encode(areaSquareMeters, forKey: .areaSquareMeters)
        try c.encode(spaceType, forKey: .spaceType)
        try c.encode(designStyle, forKey: .designStyle)
        try c.encode(quality, forKey: .quality)
        try c.encode(region, forKey: .region)
        try c.encodeIfPresent(targetBudget, forKey: .targetBudget)
        try c.encode(includeRoughWorksBoost, forKey: .includeRoughWorksBoost)
        try c.encode(oldFundBoost, forKey: .oldFundBoost)
        try c.encode(lines, forKey: .lines)
        try c.encode(phases, forKey: .phases)
    }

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
            lines: project.lines,
            phases: project.phases
        )
    }
}

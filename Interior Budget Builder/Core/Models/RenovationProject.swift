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
    /// Payment milestones as % of total; amounts follow `totalEffective`.
    var phases: [RenovationPhase]

    enum CodingKeys: String, CodingKey {
        case id, name, areaSquareMeters, spaceType, designStyle, quality, targetBudget, lines, notes
        case includeRoughWorksBoost, oldFundBoost, region, savedScenarios, history, phases
    }

    init(
        id: UUID,
        name: String,
        areaSquareMeters: Double,
        spaceType: SpaceType,
        designStyle: DesignStyle,
        quality: QualityTier,
        targetBudget: Decimal?,
        lines: [BudgetLine],
        notes: String,
        includeRoughWorksBoost: Bool,
        oldFundBoost: Bool,
        region: BudgetRegion,
        savedScenarios: [SavedBudgetScenario],
        history: [BudgetHistoryEntry],
        phases: [RenovationPhase] = RenovationPhase.defaultPaymentSchedule()
    ) {
        self.id = id
        self.name = name
        self.areaSquareMeters = areaSquareMeters
        self.spaceType = spaceType
        self.designStyle = designStyle
        self.quality = quality
        self.targetBudget = targetBudget
        self.lines = lines
        self.notes = notes
        self.includeRoughWorksBoost = includeRoughWorksBoost
        self.oldFundBoost = oldFundBoost
        self.region = region
        self.savedScenarios = savedScenarios
        self.history = history
        self.phases = phases
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        areaSquareMeters = try c.decode(Double.self, forKey: .areaSquareMeters)
        spaceType = try c.decode(SpaceType.self, forKey: .spaceType)
        designStyle = try c.decode(DesignStyle.self, forKey: .designStyle)
        quality = try c.decode(QualityTier.self, forKey: .quality)
        targetBudget = try c.decodeIfPresent(Decimal.self, forKey: .targetBudget)
        lines = try c.decode([BudgetLine].self, forKey: .lines)
        notes = try c.decode(String.self, forKey: .notes)
        includeRoughWorksBoost = try c.decode(Bool.self, forKey: .includeRoughWorksBoost)
        oldFundBoost = try c.decode(Bool.self, forKey: .oldFundBoost)
        region = try c.decode(BudgetRegion.self, forKey: .region)
        savedScenarios = try c.decode([SavedBudgetScenario].self, forKey: .savedScenarios)
        history = try c.decode([BudgetHistoryEntry].self, forKey: .history)
        phases = try c.decodeIfPresent([RenovationPhase].self, forKey: .phases) ?? RenovationPhase.defaultPaymentSchedule()
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(areaSquareMeters, forKey: .areaSquareMeters)
        try c.encode(spaceType, forKey: .spaceType)
        try c.encode(designStyle, forKey: .designStyle)
        try c.encode(quality, forKey: .quality)
        try c.encodeIfPresent(targetBudget, forKey: .targetBudget)
        try c.encode(lines, forKey: .lines)
        try c.encode(notes, forKey: .notes)
        try c.encode(includeRoughWorksBoost, forKey: .includeRoughWorksBoost)
        try c.encode(oldFundBoost, forKey: .oldFundBoost)
        try c.encode(region, forKey: .region)
        try c.encode(savedScenarios, forKey: .savedScenarios)
        try c.encode(history, forKey: .history)
        try c.encode(phases, forKey: .phases)
    }

    var totalCalculated: Decimal {
        lines.reduce(0) { $0 + $1.calculatedAmount }
    }

    var totalEffective: Decimal {
        lines.reduce(0) { $0 + $1.effectiveAmount }
    }

    var sortedPhases: [RenovationPhase] {
        phases.sorted(by: { $0.sortOrder < $1.sortOrder })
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

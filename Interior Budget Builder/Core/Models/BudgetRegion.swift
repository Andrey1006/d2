import Foundation

enum BudgetRegion: String, CaseIterable, Codable, Identifiable {
    case globalCityHighCost
    case majorCity
    case largeCity
    case lowerCostRegion
    case baseline

    var id: String { rawValue }

    static var allCases: [BudgetRegion] {
        [
            .globalCityHighCost,
            .majorCity,
            .largeCity,
            .lowerCostRegion,
            .baseline
        ]
    }

    var title: String {
        switch self {
        case .globalCityHighCost: return "Global city (high cost)"
        case .majorCity: return "Major city"
        case .largeCity: return "Large city"
        case .lowerCostRegion: return "Lower-cost region"
        case .baseline: return "Baseline"
        }
    }

    var costMultiplier: Double {
        switch self {
        case .globalCityHighCost: return 1.18
        case .majorCity: return 1.12
        case .largeCity: return 1.06
        case .lowerCostRegion: return 0.96
        case .baseline: return 1.00
        }
    }
}

extension BudgetRegion {
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)

        if let v = BudgetRegion(rawValue: raw) {
            self = v
            return
        }

        switch raw {
        case "moscow":
            self = .globalCityHighCost
        case "spb":
            self = .majorCity
        case "millionPlus":
            self = .largeCity
        case "regional":
            self = .lowerCostRegion
        case "baseline":
            self = .baseline
        default:
            self = .baseline
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

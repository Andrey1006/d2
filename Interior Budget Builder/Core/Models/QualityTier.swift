import Foundation

enum QualityTier: String, CaseIterable, Codable, Identifiable {
    case economy
    case standard
    case comfort
    case premium

    var id: String { rawValue }

    var title: String {
        switch self {
        case .economy: return "Economy"
        case .standard: return "Standard"
        case .comfort: return "Comfort"
        case .premium: return "Premium"
        }
    }

    var multiplier: Double {
        switch self {
        case .economy: return 0.78
        case .standard: return 0.92
        case .comfort: return 1.00
        case .premium: return 1.22
        }
    }
}

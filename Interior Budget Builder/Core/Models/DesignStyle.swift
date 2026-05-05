import Foundation

enum DesignStyle: String, CaseIterable, Codable, Identifiable {
    case minimal
    case scandinavian
    case contemporary
    case classic
    case eclectic
    case industrial

    var id: String { rawValue }

    var title: String {
        switch self {
        case .minimal: return "Minimal"
        case .scandinavian: return "Scandinavian"
        case .contemporary: return "Contemporary"
        case .classic: return "Classic"
        case .eclectic: return "Eclectic"
        case .industrial: return "Industrial loft"
        }
    }

    var multiplier: Double {
        switch self {
        case .minimal: return 0.92
        case .scandinavian: return 0.98
        case .contemporary: return 1.00
        case .classic: return 1.12
        case .eclectic: return 1.08
        case .industrial: return 1.04
        }
    }
}

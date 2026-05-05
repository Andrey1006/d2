import Foundation

enum SpaceType: String, CaseIterable, Codable, Identifiable {
    case wholeApartment
    case living
    case kitchen
    case bathroom
    case bedroom
    case hallway
    case kidsRoom
    case homeOffice
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .wholeApartment: return "Whole home / unit"
        case .living: return "Living room"
        case .kitchen: return "Kitchen"
        case .bathroom: return "Bathroom"
        case .bedroom: return "Bedroom"
        case .hallway: return "Hallway"
        case .kidsRoom: return "Kids room"
        case .homeOffice: return "Home office"
        case .other: return "Other"
        }
    }

    var baseCostPerSquareMeter: Double {
        switch self {
        case .wholeApartment: return 52_000
        case .living: return 48_000
        case .kitchen: return 62_000
        case .bathroom: return 78_000
        case .bedroom: return 42_000
        case .hallway: return 38_000
        case .kidsRoom: return 45_000
        case .homeOffice: return 46_000
        case .other: return 50_000
        }
    }
}

import SwiftUI

enum BudgetCategory: String, CaseIterable, Codable, Identifiable {
    case finishing
    case furniture
    case lighting
    case appliances
    case plumbingHVAC
    case designSupervision
    case logisticsContingency

    var id: String { rawValue }

    var title: String {
        switch self {
        case .finishing: return "Finishes & final work"
        case .furniture: return "Furniture & storage"
        case .lighting: return "Lighting"
        case .appliances: return "Appliances"
        case .plumbingHVAC: return "Plumbing & HVAC"
        case .designSupervision: return "Design & supervision"
        case .logisticsContingency: return "Logistics & contingency"
        }
    }

    var shortTitle: String {
        switch self {
        case .finishing: return "Finishes"
        case .furniture: return "Furniture"
        case .lighting: return "Lighting"
        case .appliances: return "Appliances"
        case .plumbingHVAC: return "Plumbing"
        case .designSupervision: return "Design"
        case .logisticsContingency: return "Buffer"
        }
    }

    var emoji: String {
        switch self {
        case .finishing: return "🧱"
        case .furniture: return "🛋"
        case .lighting: return "💡"
        case .appliances: return "🔌"
        case .plumbingHVAC: return "🚿"
        case .designSupervision: return "📐"
        case .logisticsContingency: return "📦"
        }
    }

    var defaultWeight: Double {
        switch self {
        case .finishing: return 0.34
        case .furniture: return 0.22
        case .lighting: return 0.06
        case .appliances: return 0.12
        case .plumbingHVAC: return 0.10
        case .designSupervision: return 0.08
        case .logisticsContingency: return 0.08
        }
    }

    var chartColor: Color {
        switch self {
        case .finishing: return AppColors.deepBlue.opacity(0.85)
        case .furniture: return AppColors.softBlue
        case .lighting: return AppColors.softBlue.opacity(0.55)
        case .appliances: return AppColors.amber.opacity(0.9)
        case .plumbingHVAC: return AppColors.deepBlue.opacity(0.55)
        case .designSupervision: return AppColors.gold
        case .logisticsContingency: return AppColors.amber.opacity(0.65)
        }
    }
}

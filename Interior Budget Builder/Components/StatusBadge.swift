import SwiftUI

enum BudgetStatusKind {
    case over
    case tight
    case balanced
    case under

    var title: String {
        switch self {
        case .over: return "Over budget"
        case .tight: return "At limit"
        case .balanced: return "On track"
        case .under: return "Under budget"
        }
    }

    var systemImage: String {
        switch self {
        case .over: return "exclamationmark.octagon.fill"
        case .tight: return "exclamationmark.triangle.fill"
        case .balanced: return "checkmark.seal.fill"
        case .under: return "leaf.fill"
        }
    }

    var foreground: Color {
        switch self {
        case .over: return .white
        case .tight: return AppColors.deepBlue
        case .balanced: return AppColors.deepBlue
        case .under: return AppColors.deepBlue
        }
    }

    var background: Color {
        switch self {
        case .over: return AppColors.danger
        case .tight: return AppColors.amber.opacity(0.35)
        case .balanced: return AppColors.softBlue.opacity(0.22)
        case .under: return AppColors.success.opacity(0.22)
        }
    }
}

struct StatusBadge: View {
    let kind: BudgetStatusKind

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: kind.systemImage)
                .font(.caption.weight(.semibold))
            Text(kind.title)
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(kind.foreground)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule(style: .continuous)
                .fill(kind.background)
        )
        .overlay(
            Capsule(style: .continuous)
                .stroke(AppColors.borderSubtle, lineWidth: 1)
        )
    }
}

enum BudgetStatusEvaluator {
    static func status(total: Decimal, cap: Decimal?) -> BudgetStatusKind {
        guard let cap, cap > 0 else { return .balanced }
        let ratio = (total as NSDecimalNumber).doubleValue / (cap as NSDecimalNumber).doubleValue
        if ratio > 1.05 { return .over }
        if ratio > 0.97 { return .tight }
        if ratio < 0.90 { return .under }
        return .balanced
    }
}

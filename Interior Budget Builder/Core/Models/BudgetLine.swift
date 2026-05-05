import Foundation

struct BudgetLine: Codable, Identifiable, Equatable {
    var category: BudgetCategory
    var calculatedAmount: Decimal
    var manualAmount: Decimal?

    var id: String { category.rawValue }

    var effectiveAmount: Decimal {
        manualAmount ?? calculatedAmount
    }
}

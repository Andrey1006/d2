import Foundation

struct BudgetHistoryEntry: Codable, Identifiable, Equatable {
    var id: UUID
    var date: Date
    var message: String
    var totalAfter: Decimal

    init(id: UUID = UUID(), date: Date = Date(), message: String, totalAfter: Decimal) {
        self.id = id
        self.date = date
        self.message = message
        self.totalAfter = totalAfter
    }
}

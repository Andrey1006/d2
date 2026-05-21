import Foundation

/// Payment milestone: a share of the project total (percent) with optional note (e.g. timing).
struct RenovationPhase: Codable, Identifiable, Equatable {
    var id: UUID
    var title: String
    var sortOrder: Int
    /// Share of project total, 0…100. Displayed amounts use current `totalEffective`.
    var percentOfTotal: Double
    var note: String

    static func defaultPaymentSchedule() -> [RenovationPhase] {
        let items: [(String, Double)] = [
            ("Design & approvals", 10),
            ("Rough-in / shell", 25),
            ("Finishes", 35),
            ("Furniture & install", 20),
            ("Close-out & contingency", 10)
        ]
        return items.enumerated().map { i, pair in
            RenovationPhase(
                id: UUID(),
                title: pair.0,
                sortOrder: i,
                percentOfTotal: pair.1,
                note: ""
            )
        }
    }

    static func percentSum(_ phases: [RenovationPhase]) -> Double {
        phases.reduce(0) { $0 + max(0, $1.percentOfTotal) }
    }

    static func normalized(_ phases: [RenovationPhase], targetSum: Double = 100) -> [RenovationPhase] {
        let sum = percentSum(phases)
        guard sum > 0 else { return defaultPaymentSchedule() }
        let factor = targetSum / sum
        return phases.map { p in
            var q = p
            q.percentOfTotal = max(0, p.percentOfTotal * factor)
            return q
        }
    }

    static func paymentAmount(for phase: RenovationPhase, total: Decimal) -> Decimal {
        let raw = total * Decimal(phase.percentOfTotal) / 100
        var value = raw
        var result = Decimal()
        NSDecimalRound(&result, &value, 0, .plain)
        return result
    }
}

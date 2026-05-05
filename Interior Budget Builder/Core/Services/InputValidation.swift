import Foundation

enum ValidationFailure: Error, Equatable {
    case message(String)
}

enum InputValidation {
    static let areaRange: ClosedRange<Double> = 1 ... 20_000

    static func validateAreaText(_ text: String) -> Result<Double, ValidationFailure> {
        let normalized = text.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else {
            return .failure(.message("Enter area."))
        }
        guard let value = Double(normalized), value.isFinite else {
            return .failure(.message("Area must be a number."))
        }
        guard areaRange.contains(value) else {
            return .failure(.message("Area must be between \(Int(areaRange.lowerBound)) and \(Int(areaRange.upperBound)) m²."))
        }
        return .success(value)
    }

    static func validateOptionalBudgetText(_ text: String) -> Result<Decimal?, ValidationFailure> {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return .success(nil) }
        guard let value = Decimal(string: trimmed.replacingOccurrences(of: ",", with: ".")) else {
            return .failure(.message("Budget cap must be a number."))
        }
        if value <= 0 {
            return .failure(.message("Budget cap must be greater than zero."))
        }
        if value > 999_999_999_999 {
            return .failure(.message("Budget cap is too large—check your input."))
        }
        return .success(value)
    }

    static func validateHiddenCostsBaseText(_ text: String) -> Result<Decimal, ValidationFailure> {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return .failure(.message("Enter a base amount."))
        }
        guard let value = Decimal(string: trimmed.replacingOccurrences(of: ",", with: ".")) else {
            return .failure(.message("Amount must be a number."))
        }
        if value <= 0 {
            return .failure(.message("Amount must be greater than zero."))
        }
        if value > 999_999_999_999 {
            return .failure(.message("Amount is too large."))
        }
        return .success(value)
    }
}

extension ValidationFailure: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .message(let text): return text
        }
    }
}

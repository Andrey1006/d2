import SwiftUI

struct MoneyText: View {
    let value: Decimal

    private var formatter: NumberFormatter {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = AppCurrency.code
        f.locale = Locale(identifier: "en_US")
        f.maximumFractionDigits = 0
        return f
    }

    var body: some View {
        Text(formatted)
            .animation(.spring(response: 0.45, dampingFraction: 0.86), value: formatted)
    }

    private var formatted: String {
        formatter.string(from: value as NSDecimalNumber) ?? "—"
    }
}

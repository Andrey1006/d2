import SwiftUI

struct HiddenCostsCalculatorView: View {
    @State private var baseText: String = ""
    @State private var reservePercent: Double = 10
    @State private var logisticsPercent: Double = 4
    @State private var coordinationPercent: Double = 3
    @State private var validationMessage: String?
    @State private var showValidation = false

    private var baseDecimal: Decimal? {
        let normalized = baseText.replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return Decimal(string: normalized)
    }

    private var multiplier: Decimal {
        let extra = Decimal(reservePercent + logisticsPercent + coordinationPercent) / 100
        return 1 + extra
    }

    private var totalWithHidden: Decimal {
        guard let b = baseDecimal, b > 0 else { return 0 }
        return (b * multiplier).rounded(scale: 0, mode: .plain)
    }

    private var hiddenPart: Decimal {
        max(totalWithHidden - (baseDecimal ?? 0), 0)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                IBBCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Hidden & soft costs")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("Enter a base amount (for example your current project total) and uplift percentages—a rough “total cost of ownership” view.")
                            .font(.footnote)
                            .foregroundStyle(AppColors.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 12) {
                        IBBTextField(
                            title: "Base amount",
                            placeholder: "e.g. estimate total",
                            text: $baseText,
                            keyboardType: .numberPad
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 14) {
                        percentRow(title: "Contingency reserve", value: $reservePercent)
                        percentRow(title: "Logistics, storage, hoisting", value: $logisticsPercent)
                        percentRow(title: "Coordination & small approvals", value: $coordinationPercent)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Total with uplifts")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        MoneyText(value: totalWithHidden)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(AppColors.amber)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("Above base: \(format(hiddenPart))")
                            .font(.footnote)
                            .foregroundStyle(AppColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .scrollIndicators(.hidden)
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle("Hidden costs")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Validate") {
                    switch InputValidation.validateHiddenCostsBaseText(baseText.replacingOccurrences(of: " ", with: "")) {
                    case .failure(let err):
                        validationMessage = err.localizedDescription
                        showValidation = true
                    case .success:
                        validationMessage = nil
                        showValidation = false
                    }
                }
            }
        }
        .ibbHidesTabBarWhenPushed()
        .alert("Check your input", isPresented: $showValidation, actions: {
            Button("OK", role: .cancel) {}
        }, message: {
            Text(validationMessage ?? "")
        })
    }

    private func percentRow(title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AppColors.textPrimary)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Text("\(Int(value.wrappedValue))%")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(AppColors.softBlue)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Slider(value: value, in: 0 ... 25, step: 1)
                .tint(AppColors.softBlue)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func format(_ d: Decimal) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "en_US")
        f.maximumFractionDigits = 0
        return f.string(from: d as NSDecimalNumber) ?? "\(d)"
    }
}

private extension Decimal {
    func rounded(scale: Int, mode: NSDecimalNumber.RoundingMode) -> Decimal {
        var value = self
        var result = Decimal()
        NSDecimalRound(&result, &value, scale, mode)
        return result
    }
}

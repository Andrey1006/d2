import SwiftUI

struct CategoryDetailView: View {
    let projectID: UUID
    let category: BudgetCategory

    @EnvironmentObject private var store: ProjectStore

    @State private var amountText: String = ""

    var body: some View {
        Group {
            if let project = store.projects.first(where: { $0.id == projectID }),
               let line = project.line(for: category) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        IBBCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("\(category.emoji) \(category.title)")
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(AppColors.textPrimary)
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                HStack {
                                    Text("Model estimate")
                                        .foregroundStyle(AppColors.textSecondary)
                                    Spacer(minLength: 8)
                                    MoneyText(value: line.calculatedAmount)
                                        .font(.headline.weight(.semibold))
                                        .foregroundStyle(AppColors.deepBlue)
                                        .multilineTextAlignment(.trailing)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        IBBCard {
                            VStack(alignment: .leading, spacing: 14) {
                                IBBTextField(
                                    title: "Manual amount",
                                    placeholder: "Leave empty to use the model estimate",
                                    text: $amountText,
                                    keyboardType: .decimalPad
                                )

                                VStack(spacing: 10) {
                                    IBBPrimaryButton("Apply", systemImage: "checkmark.circle.fill") {
                                        applyManual()
                                    }
                                    .frame(maxWidth: .infinity)

                                    Button {
                                        store.resetLineToCalculated(projectID: projectID, category: category)
                                        amountText = ""
                                    } label: {
                                        Text("Reset")
                                            .font(.headline.weight(.semibold))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 14)
                                            .foregroundStyle(AppColors.deepBlue)
                                            .background(
                                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                    .fill(Color.white.opacity(0.92))
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                            .stroke(AppColors.borderSubtle, lineWidth: 1)
                                                    )
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        IBBCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Category total")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AppColors.textSecondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                MoneyText(value: line.effectiveAmount)
                                    .font(.title2.weight(.bold))
                                    .foregroundStyle(AppColors.amber)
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
            } else {
                EmptyStateView(
                    title: "Category unavailable",
                    systemImage: "exclamationmark.triangle",
                    description: "The project may have been removed or changed."
                )
            }
        }
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle(category.shortTitle)
        .navigationBarTitleDisplayMode(.inline)
        .ibbHidesTabBarWhenPushed()
        .onAppear {
            syncAmountText()
        }
    }

    private func syncAmountText() {
        guard let project = store.projects.first(where: { $0.id == projectID }),
              let line = project.line(for: category) else { return }

        if let manual = line.manualAmount {
            amountText = NSDecimalNumber(decimal: manual).stringValue
        } else {
            amountText = ""
        }
    }

    private func applyManual() {
        let trimmed = amountText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            store.resetLineToCalculated(projectID: projectID, category: category)
            syncAmountText()
            return
        }

        guard let value = Decimal(string: trimmed.replacingOccurrences(of: ",", with: ".")) else { return }
        store.updateLineManualAmount(projectID: projectID, category: category, amount: max(value, 0))
        syncAmountText()
    }
}

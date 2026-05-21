import SwiftUI

struct CalculationResultView: View {
    let project: RenovationProject
    let onClose: () -> Void

    @State private var showSaveScenario = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                IBBCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Estimated total")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)

                        MoneyText(value: project.totalEffective)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(AppColors.amber)

                        StatusBadge(
                            kind: BudgetStatusEvaluator.status(
                                total: project.totalEffective,
                                cap: project.targetBudget
                            )
                        )
                    }
                }

                PaymentPhasesReadOnlyCard(
                    title: "Payment plan",
                    subtitle: "Amounts follow your phase percents × this total.",
                    phases: project.sortedPhases,
                    total: project.totalEffective
                )

                IBBCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Breakdown")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)
                        BudgetSegmentBar(lines: project.lines)
                    }
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("By category")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)

                        ForEach(project.lines) { line in
                            HStack {
                                Text("\(line.category.emoji) \(line.category.shortTitle)")
                                    .foregroundStyle(AppColors.textPrimary)
                                Spacer()
                                MoneyText(value: line.effectiveAmount)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AppColors.deepBlue)
                            }
                            .padding(.vertical, 6)
                            Divider()
                        }
                    }
                }

                IBBPrimaryButton("Save as scenario", systemImage: "bookmark.fill") {
                    showSaveScenario = true
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .scrollIndicators(.hidden)
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle("Result")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { onClose() }
                    .fontWeight(.semibold)
            }
        }
        .sheet(isPresented: $showSaveScenario) {
            SaveScenarioSheet(projectID: project.id)
        }
    }
}

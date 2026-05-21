import SwiftUI

struct BudgetView: View {
    @EnvironmentObject private var store: ProjectStore
    @State private var showAnalytics = false

    var body: some View {
        Group {
            if let project = store.activeProject {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        IBBCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Summary")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AppColors.textSecondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                MoneyText(value: project.totalEffective)
                                    .font(.title2.weight(.bold))
                                    .foregroundStyle(AppColors.amber)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                BudgetSegmentBar(lines: project.lines)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        PaymentPhasesReadOnlyCard(
                            title: "Phases & payments",
                            subtitle: "Each row is your current total × the phase percent. Edit phases when editing the project.",
                            phases: project.sortedPhases,
                            total: project.totalEffective
                        )

                        Button {
                            showAnalytics = true
                        } label: {
                            HStack {
                                Label("Open analytics", systemImage: "chart.bar.xaxis")
                                    .foregroundStyle(AppColors.textPrimary)
                                Spacer(minLength: 8)
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(AppColors.textSecondary.opacity(0.35))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .fill(Color.white.opacity(0.92))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                                            .stroke(AppColors.borderSubtle, lineWidth: 1)
                                    )
                            )
                        }
                        .buttonStyle(.plain)

                        Text("Categories")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 2)

                        ForEach(project.lines) { line in
                            NavigationLink {
                                CategoryDetailView(projectID: project.id, category: line.category)
                            } label: {
                                BudgetLineRow(line: line, total: project.totalEffective)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(16)
                                    .background(
                                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                                            .fill(Color.white.opacity(0.92))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                                    .stroke(AppColors.borderSubtle, lineWidth: 1)
                                            )
                                    )
                                    .shadow(color: AppColors.deepBlue.opacity(0.06), radius: 14, x: 0, y: 8)
                            }
                            .buttonStyle(.plain)
                        }

                        IBBPrimaryButton("Reset manual overrides", systemImage: "arrow.uturn.backward.circle.fill") {
                            store.resetAllManualAmounts(projectID: project.id)
                        }
                        .frame(maxWidth: .infinity)

                        Text("Manual amounts persist across model recalculations until you reset them.")
                            .font(.footnote)
                            .foregroundStyle(AppColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                }
                .scrollIndicators(.hidden)
            } else {
                EmptyStateView(
                    title: "No active project",
                    systemImage: "creditcard",
                    description: "Create a project on the Projects tab."
                )
            }
        }
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle("Budget")
        .sheet(isPresented: $showAnalytics) {
            if let project = store.activeProject {
                NavigationStack {
                    AnalyticsView(project: project)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Close") { showAnalytics = false }
                            }
                        }
                }
            }
        }
    }
}

private struct BudgetLineRow: View {
    let line: BudgetLine
    let total: Decimal

    private var share: Double {
        let t = (total as NSDecimalNumber).doubleValue
        guard t > 0 else { return 0 }
        return (line.effectiveAmount as NSDecimalNumber).doubleValue / t
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(line.category.emoji)
                .font(.title3)

            VStack(alignment: .leading, spacing: 4) {
                Text(line.category.shortTitle)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(AppColors.textPrimary)
                Text("\(Int((share * 100).rounded()))% of total")
                    .font(.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                MoneyText(value: line.effectiveAmount)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppColors.deepBlue)
                if line.manualAmount != nil {
                    Text("manual")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(AppColors.amber.opacity(0.18)))
                        .foregroundStyle(AppColors.deepBlue)
                }
            }

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppColors.textSecondary.opacity(0.35))
        }
    }
}

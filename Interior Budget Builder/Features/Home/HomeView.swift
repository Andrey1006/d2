import SwiftUI

struct HomeView: View {
    let goToPlanner: () -> Void

    @EnvironmentObject private var store: ProjectStore
    @State private var showSettings = false
    @State private var showAnalytics = false
    @State private var showExport = false
    @State private var showCompare = false
    @State private var showHistory = false
    @State private var showSaveScenario = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header

                if let project = store.activeProject {
                    statusCard(project)
                    totalsCard(project)
                    PaymentPhasesReadOnlyCard(
                        title: "Payment plan",
                        subtitle: "Milestone splits of your current total. Edit in Projects → your project.",
                        phases: project.sortedPhases,
                        total: project.totalEffective
                    )
                    segmentCard(project)
                    quickTips(project)
                    actions
                } else {
                    IBBCard {
                        Text("Create your first project on the Projects tab.")
                            .foregroundStyle(AppColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .scrollIndicators(.hidden)
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle("Towdler Interior")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Menu {
                    Button {
                        showCompare = true
                    } label: {
                        Label("Compare", systemImage: "arrow.left.arrow.right")
                    }
                    Button {
                        showHistory = true
                    } label: {
                        Label("Change history", systemImage: "clock.arrow.circlepath")
                    }
                    Button {
                        showSaveScenario = true
                    } label: {
                        Label("Save scenario", systemImage: "bookmark.fill")
                    }
                    .disabled(store.activeProjectID == nil)
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundStyle(AppColors.deepBlue)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gearshape.fill")
                        .foregroundStyle(AppColors.deepBlue)
                }
                .accessibilityLabel("Settings")
            }
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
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
        .sheet(isPresented: $showExport) {
            if let project = store.activeProject {
                ExportSummaryView(project: project)
            }
        }
        .sheet(isPresented: $showCompare) {
            NavigationStack {
                CompareBudgetView()
            }
        }
        .sheet(isPresented: $showHistory) {
            NavigationStack {
                BudgetHistoryView()
            }
        }
        .sheet(isPresented: $showSaveScenario) {
            if let id = store.activeProjectID {
                SaveScenarioSheet(projectID: id)
            }
        }
    }

    private var header: some View {
        IBBCard {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Dashboard")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                    Text("Your project and budget in one place")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(AppColors.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Spacer(minLength: 0)
                Text("🏠")
                    .font(.system(size: 34))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func statusCard(_ project: RenovationProject) -> some View {
        IBBCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    Text(project.name)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(AppColors.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    StatusBadge(
                        kind: BudgetStatusEvaluator.status(
                            total: project.totalEffective,
                            cap: project.targetBudget
                        )
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Text("\(Int(project.areaSquareMeters)) m² · \(project.spaceType.title) · \(project.designStyle.title) · \(project.quality.title)")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func totalsCard(_ project: RenovationProject) -> some View {
        IBBCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Key figures")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Total")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)
                        MoneyText(value: project.totalEffective)
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(AppColors.amber)
                    }
                    Spacer(minLength: 8)
                    if let cap = project.targetBudget {
                        VStack(alignment: .trailing, spacing: 6) {
                            Text("Cap")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(AppColors.textSecondary)
                            MoneyText(value: cap)
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(AppColors.deepBlue)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if let cap = project.targetBudget {
                    let delta = project.totalEffective - cap
                    let absDelta = delta < 0 ? -delta : delta
                    HStack(spacing: 8) {
                        Image(systemName: delta > 0 ? "flame.fill" : "snowflake")
                            .foregroundStyle(delta > 0 ? AppColors.danger : AppColors.success)
                        Text(delta > 0 ? "Over cap by" : "Headroom")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)
                        MoneyText(value: absDelta)
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(delta > 0 ? AppColors.danger : AppColors.success)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 4)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func segmentCard(_ project: RenovationProject) -> some View {
        IBBCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Budget mix")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                    Spacer(minLength: 0)
                    Text("📊")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                BudgetSegmentBar(lines: project.lines)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func quickTips(_ project: RenovationProject) -> some View {
        IBBCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Quick tips")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                    Spacer(minLength: 0)
                    Text("💡")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(InsightEngine.quickTips(for: project).prefix(3).enumerated()), id: \.offset) { _, tip in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "sparkles")
                                .foregroundStyle(AppColors.amber)
                                .font(.caption.weight(.bold))
                            Text(tip)
                                .font(.footnote)
                                .foregroundStyle(AppColors.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var actions: some View {
        VStack(spacing: 12) {
            IBBPrimaryButton("Open planner", systemImage: "slider.horizontal.3") {
                goToPlanner()
            }
            .frame(maxWidth: .infinity)

            IBBEqualHeightActionRow(horizontalSpacing: 12) {
                Button {
                    showAnalytics = true
                } label: {
                    IBBActionChip(title: "Analytics", systemImage: "chart.bar.fill")
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                Button {
                    if store.activeProjectID != nil {
                        store.recalculate(store.activeProjectID!)
                    }
                } label: {
                    IBBActionChip(title: "Recalculate", systemImage: "arrow.triangle.2.circlepath")
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                Button {
                    showExport = true
                } label: {
                    IBBActionChip(title: "Export", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

import SwiftUI

private enum CompareMode: String, CaseIterable, Identifiable {
    case twoProjects = "Two projects"
    case twoScenarios = "Two scenarios"

    var id: String { rawValue }
}

struct CompareBudgetView: View {
    @EnvironmentObject private var store: ProjectStore
    @Environment(\.dismiss) private var dismiss

    @State private var mode: CompareMode = .twoProjects
    @State private var leftProjectID: UUID?
    @State private var rightProjectID: UUID?
    @State private var scenarioProjectID: UUID?
    @State private var leftScenarioID: UUID?
    @State private var rightScenarioID: UUID?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                IBBCard {
                    Picker("Mode", selection: $mode) {
                        ForEach(CompareMode.allCases) { m in
                            Text(m.rawValue).tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                if store.projects.count < 2, mode == .twoProjects {
                    IBBCard {
                        Text("You need at least two projects. Duplicate or create another on the Projects tab.")
                            .foregroundStyle(AppColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else if mode == .twoScenarios, let spid = scenarioProjectID, let proj = store.projects.first(where: { $0.id == spid }), proj.savedScenarios.count < 2 {
                    IBBCard {
                        Text("Save two scenarios for the project (from the calculation result or Home), then return here to compare.")
                            .foregroundStyle(AppColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    pickers
                    comparisonCard
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .scrollIndicators(.hidden)
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle("Compare")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") { dismiss() }
            }
        }
        .onAppear {
            syncDefaults()
        }
        .onChange(of: store.projects.count) { _ in
            syncDefaults()
        }
        .onChange(of: mode) { _ in
            syncDefaults()
        }
    }

    private var pickers: some View {
        IBBCard {
            VStack(alignment: .leading, spacing: 12) {
                if mode == .twoProjects {
                    Text("Pick two projects")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    projectPicker(title: "Left", selection: $leftProjectID)
                    projectPicker(title: "Right", selection: $rightProjectID)
                } else {
                    Text("Project and two saved scenarios")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    scenarioProjectPicker
                    if let pid = scenarioProjectID,
                       let p = store.projects.first(where: { $0.id == pid }),
                       p.savedScenarios.count >= 2 {
                        scenarioPicker(title: "Scenario A", project: p, selection: $leftScenarioID)
                        scenarioPicker(title: "Scenario B", project: p, selection: $rightScenarioID)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func projectPicker(title: String, selection: Binding<UUID?>) -> some View {
        IBBLabeledControl(title: title) {
            Picker("", selection: selection) {
                ForEach(store.projects) { p in
                    Text(p.name).tag(Optional(p.id))
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .tint(AppColors.deepBlue)
        }
    }

    private var scenarioProjectPicker: some View {
        IBBLabeledControl(title: "Project") {
            Picker("", selection: $scenarioProjectID) {
                ForEach(store.projects) { p in
                    Text(p.name).tag(Optional(p.id))
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .tint(AppColors.deepBlue)
        }
    }

    private func scenarioPicker(title: String, project: RenovationProject, selection: Binding<UUID?>) -> some View {
        IBBLabeledControl(title: title) {
            Picker("", selection: selection) {
                ForEach(project.savedScenarios) { s in
                    Text(s.name).tag(Optional(s.id))
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .tint(AppColors.deepBlue)
        }
    }

    @ViewBuilder
    private var comparisonCard: some View {
        if mode == .twoProjects,
           let l = leftProjectID,
           let r = rightProjectID,
           let lp = store.projects.first(where: { $0.id == l }),
           let rp = store.projects.first(where: { $0.id == r }) {
            CompareSummaryCard(
                leftTitle: lp.name,
                rightTitle: rp.name,
                leftTotal: lp.totalEffective,
                rightTotal: rp.totalEffective,
                leftLines: lp.lines,
                rightLines: rp.lines
            )
        } else if mode == .twoScenarios,
                  let pid = scenarioProjectID ?? store.activeProjectID,
                  let p = store.projects.first(where: { $0.id == pid }),
                  let ls = leftScenarioID ?? p.savedScenarios.first?.id,
                  let rs = rightScenarioID ?? p.savedScenarios.dropFirst().first?.id,
                  let left = p.savedScenarios.first(where: { $0.id == ls }),
                  let right = p.savedScenarios.first(where: { $0.id == rs }) {
            CompareSummaryCard(
                leftTitle: left.name,
                rightTitle: right.name,
                leftTotal: left.totalEffective,
                rightTotal: right.totalEffective,
                leftLines: left.lines,
                rightLines: right.lines
            )
        }
    }

    private func syncDefaults() {
        guard !store.projects.isEmpty else { return }
        if leftProjectID == nil { leftProjectID = store.projects[0].id }
        if rightProjectID == nil {
            rightProjectID = store.projects.count > 1 ? store.projects[1].id : store.projects[0].id
        }
        if scenarioProjectID == nil {
            scenarioProjectID = store.activeProjectID ?? store.projects.first?.id
        }
        if let pid = scenarioProjectID,
           store.projects.first(where: { $0.id == pid }) == nil {
            scenarioProjectID = store.projects.first?.id
        }
        if store.projects.count > 1, leftProjectID == rightProjectID {
            rightProjectID = store.projects.first(where: { $0.id != leftProjectID })?.id ?? rightProjectID
        }
        if let pid = scenarioProjectID,
           let p = store.projects.first(where: { $0.id == pid }),
           p.savedScenarios.count >= 2 {
            if leftScenarioID == nil { leftScenarioID = p.savedScenarios[0].id }
            if rightScenarioID == nil { rightScenarioID = p.savedScenarios[1].id }
        }
    }
}

private struct CompareSummaryCard: View {
    let leftTitle: String
    let rightTitle: String
    let leftTotal: Decimal
    let rightTotal: Decimal
    let leftLines: [BudgetLine]
    let rightLines: [BudgetLine]

    private func deltaSign(_ d: Decimal) -> Double {
        (d as NSDecimalNumber).doubleValue
    }

    private var leftMap: [BudgetCategory: Decimal] {
        Dictionary(uniqueKeysWithValues: leftLines.map { ($0.category, $0.effectiveAmount) })
    }

    private var rightMap: [BudgetCategory: Decimal] {
        Dictionary(uniqueKeysWithValues: rightLines.map { ($0.category, $0.effectiveAmount) })
    }

    var body: some View {
        IBBCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(leftTitle)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)
                        MoneyText(value: leftTotal)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(AppColors.deepBlue)
                    }
                    Spacer(minLength: 8)
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(rightTitle)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)
                        MoneyText(value: rightTotal)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(AppColors.amber)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                let delta = rightTotal - leftTotal
                HStack {
                    Text("Total difference")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                    Spacer(minLength: 8)
                    MoneyText(value: delta)
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(deltaSign(delta) >= 0 ? AppColors.danger : AppColors.success)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Divider()

                ForEach(BudgetCategory.allCases) { cat in
                    let a = leftMap[cat] ?? 0
                    let b = rightMap[cat] ?? 0
                    let d = b - a
                    HStack {
                        Text("\(cat.emoji) \(cat.shortTitle)")
                            .font(.footnote)
                            .foregroundStyle(AppColors.textPrimary)
                        Spacer(minLength: 8)
                        MoneyText(value: d)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(deltaSign(d) > 0 ? AppColors.danger : (deltaSign(d) < 0 ? AppColors.success : AppColors.textSecondary))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

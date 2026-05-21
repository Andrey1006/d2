import SwiftUI

struct ProjectEditorView: View {
    enum Mode {
        case create
        case edit(RenovationProject)
    }

    let mode: Mode
    let onSave: (RenovationProject) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var areaText: String = ""
    @State private var spaceType: SpaceType = .wholeApartment
    @State private var designStyle: DesignStyle = .contemporary
    @State private var quality: QualityTier = .comfort
    @State private var region: BudgetRegion = .baseline
    @State private var capText: String = ""
    @State private var notes: String = ""
    @State private var roughBoost: Bool = false
    @State private var oldFundBoost: Bool = false
    @State private var phases: [RenovationPhase] = RenovationPhase.defaultPaymentSchedule()

    @State private var projectID = UUID()
    @State private var showValidation = false
    @State private var validationMessage = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                IBBCard {
                    VStack(alignment: .leading, spacing: 14) {
                        sectionHeader("About the project")
                        IBBTextField(title: "Name", placeholder: "Project name", text: $name)
                        IBBTextField(title: "Area, m²", placeholder: "0", text: $areaText, keyboardType: .decimalPad)
                        IBBLabeledControl(title: "Space type") {
                            Picker("", selection: $spaceType) {
                                ForEach(SpaceType.allCases) { t in
                                    Text(t.title).tag(t)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .tint(AppColors.deepBlue)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 14) {
                        sectionHeader("Region")
                        IBBLabeledControl(title: "Market factor") {
                            Picker("", selection: $region) {
                                ForEach(BudgetRegion.allCases) { r in
                                    Text("\(r.title) (×\(String(format: "%.2f", r.costMultiplier)))").tag(r)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .tint(AppColors.deepBlue)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 14) {
                        sectionHeader("Style & quality")
                        IBBLabeledControl(title: "Style") {
                            Picker("", selection: $designStyle) {
                                ForEach(DesignStyle.allCases) { s in
                                    Text(s.title).tag(s)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .tint(AppColors.deepBlue)
                        }
                        IBBLabeledControl(title: "Tier") {
                            Picker("", selection: $quality) {
                                ForEach(QualityTier.allCases) { q in
                                    Text(q.title).tag(q)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .tint(AppColors.deepBlue)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 14) {
                        sectionHeader("Cap")
                        IBBTextField(
                            title: "Target budget",
                            placeholder: "Optional",
                            text: $capText,
                            keyboardType: .numberPad
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 14) {
                        sectionHeader("Conditions")
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle("Heavy rough-in / demolition", isOn: $roughBoost)
                                .tint(AppColors.softBlue)
                            Toggle("Old building / unpredictable substrate", isOn: $oldFundBoost)
                                .tint(AppColors.softBlue)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 14) {
                        sectionHeader("Payment phases")
                        Text("Split the estimate into milestones (percent of total). Amounts on Home and Budget follow the current total.")
                            .font(.footnote)
                            .foregroundStyle(AppColors.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        ForEach(Array(phasesSorted.enumerated()), id: \.element.id) { index, phase in
                            phaseEditorRow(phase, showsDivider: index < phasesSorted.count - 1)
                        }

                        HStack {
                            Text("Percent total")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(AppColors.textSecondary)
                            Spacer()
                            Text("\(Int(phasePercentSum.rounded()))%")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(abs(phasePercentSum - 100) < 0.6 ? AppColors.success : AppColors.amber)
                        }
                        .padding(.top, 4)

                        HStack(spacing: 10) {
                            Button {
                                phases = RenovationPhase.normalized(phases, targetSum: 100)
                                reindexPhaseSortOrder()
                            } label: {
                                Text("Normalize to 100%")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(AppColors.softBlue)

                            Button {
                                phases = RenovationPhase.defaultPaymentSchedule()
                            } label: {
                                Text("Defaults")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(AppColors.deepBlue)
                        }

                        Button {
                            let next = phasesSorted.count
                            phases.append(
                                RenovationPhase(
                                    id: UUID(),
                                    title: "New milestone",
                                    sortOrder: next,
                                    percentOfTotal: 0,
                                    note: ""
                                )
                            )
                            reindexPhaseSortOrder()
                        } label: {
                            Label("Add milestone", systemImage: "plus.circle.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppColors.softBlue)
                        }
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 14) {
                        sectionHeader("Notes")
                        IBBMultilineTextField(title: nil, placeholder: "Short project notes", text: $notes)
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
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    guard validate() else { return }
                    onSave(makeProject())
                }
                .fontWeight(.semibold)
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .alert("Check your input", isPresented: $showValidation, actions: {
            Button("OK", role: .cancel) {}
        }, message: {
            Text(validationMessage)
        })
        .onAppear {
            switch mode {
            case .create:
                projectID = UUID()
                name = ""
                areaText = ""
                capText = ""
                notes = ""
                region = .baseline
                phases = RenovationPhase.defaultPaymentSchedule()
            case .edit(let p):
                projectID = p.id
                name = p.name
                areaText = String(format: "%g", p.areaSquareMeters)
                spaceType = p.spaceType
                designStyle = p.designStyle
                quality = p.quality
                region = p.region
                if let cap = p.targetBudget {
                    capText = NSDecimalNumber(decimal: cap).stringValue
                }
                notes = p.notes
                roughBoost = p.includeRoughWorksBoost
                oldFundBoost = p.oldFundBoost
                phases = p.sortedPhases
                reindexPhaseSortOrder()
            }
        }
    }

    private var phasesSorted: [RenovationPhase] {
        phases.sorted(by: { $0.sortOrder < $1.sortOrder })
    }

    private var phasePercentSum: Double {
        RenovationPhase.percentSum(phases)
    }

    @ViewBuilder
    private func phaseEditorRow(_ phase: RenovationPhase, showsDivider: Bool) -> some View {
        let canDelete = phases.count > 1
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 10) {
                    IBBTextField(title: "Milestone", placeholder: "Title", text: phaseTitleBinding(phase.id))
                    HStack(spacing: 12) {
                        IBBTextField(title: "% of total", placeholder: "0", text: phasePercentBinding(phase.id), keyboardType: .decimalPad)
                            .frame(maxWidth: 160)
                        Spacer(minLength: 0)
                    }
                    IBBTextField(title: "Note (optional)", placeholder: "e.g. after design sign-off", text: phaseNoteBinding(phase.id))
                }

                VStack(spacing: 6) {
                    if let idx = phasesSorted.firstIndex(where: { $0.id == phase.id }), idx > 0 {
                        Button {
                            movePhase(id: phase.id, direction: -1)
                        } label: {
                            Image(systemName: "chevron.up.circle.fill")
                                .font(.title3)
                                .foregroundStyle(AppColors.softBlue)
                        }
                        .buttonStyle(.plain)
                    }
                    if let idx = phasesSorted.firstIndex(where: { $0.id == phase.id }), idx < phasesSorted.count - 1 {
                        Button {
                            movePhase(id: phase.id, direction: 1)
                        } label: {
                            Image(systemName: "chevron.down.circle.fill")
                                .font(.title3)
                                .foregroundStyle(AppColors.softBlue)
                        }
                        .buttonStyle(.plain)
                    }
                    if canDelete {
                        Button {
                            removePhase(id: phase.id)
                        } label: {
                            Image(systemName: "trash.circle.fill")
                                .font(.title3)
                                .foregroundStyle(AppColors.danger.opacity(0.85))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.vertical, 6)
        if showsDivider {
            Divider()
        }
    }

    private func phaseTitleBinding(_ id: UUID) -> Binding<String> {
        Binding(
            get: { phases.first(where: { $0.id == id })?.title ?? "" },
            set: { newValue in
                if let i = phases.firstIndex(where: { $0.id == id }) {
                    phases[i].title = newValue
                }
            }
        )
    }

    private func phasePercentBinding(_ id: UUID) -> Binding<String> {
        Binding(
            get: {
                guard let v = phases.first(where: { $0.id == id }) else { return "" }
                if abs(v.percentOfTotal - Double(Int(v.percentOfTotal))) < 0.001 {
                    return String(Int(v.percentOfTotal))
                }
                return String(format: "%g", v.percentOfTotal)
            },
            set: { newValue in
                let cleaned = newValue.replacingOccurrences(of: ",", with: ".")
                guard let d = Double(cleaned), let i = phases.firstIndex(where: { $0.id == id }) else { return }
                phases[i].percentOfTotal = min(100, max(0, d))
            }
        )
    }

    private func phaseNoteBinding(_ id: UUID) -> Binding<String> {
        Binding(
            get: { phases.first(where: { $0.id == id })?.note ?? "" },
            set: { newValue in
                if let i = phases.firstIndex(where: { $0.id == id }) {
                    phases[i].note = newValue
                }
            }
        )
    }

    private func reindexPhaseSortOrder() {
        var sorted = phases.sorted(by: { $0.sortOrder < $1.sortOrder })
        for i in sorted.indices {
            sorted[i].sortOrder = i
        }
        phases = sorted
    }

    private func movePhase(id: UUID, direction: Int) {
        var ordered = phasesSorted
        guard let idx = ordered.firstIndex(where: { $0.id == id }) else { return }
        let next = idx + direction
        guard ordered.indices.contains(next) else { return }
        ordered.swapAt(idx, next)
        for i in ordered.indices {
            ordered[i].sortOrder = i
        }
        phases = ordered
    }

    private func removePhase(id: UUID) {
        guard phases.count > 1 else { return }
        phases.removeAll { $0.id == id }
        reindexPhaseSortOrder()
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AppColors.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var title: String {
        switch mode {
        case .create: return "New project"
        case .edit: return "Project"
        }
    }

    private func validate() -> Bool {
        switch InputValidation.validateAreaText(areaText) {
        case .failure(let err):
            validationMessage = err.localizedDescription
            showValidation = true
            return false
        case .success:
            break
        }
        switch InputValidation.validateOptionalBudgetText(capText) {
        case .failure(let err):
            validationMessage = err.localizedDescription
            showValidation = true
            return false
        case .success:
            break
        }
        return true
    }

    private func makeProject() -> RenovationProject {
        let area: Double = {
            switch InputValidation.validateAreaText(areaText) {
            case .success(let v): return v
            case .failure: return 1
            }
        }()
        let cap: Decimal? = {
            switch InputValidation.validateOptionalBudgetText(capText) {
            case .success(let v): return v
            case .failure: return nil
            }
        }()

        var project = RenovationProject(
            id: projectID,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            areaSquareMeters: max(area, 1),
            spaceType: spaceType,
            designStyle: designStyle,
            quality: quality,
            targetBudget: cap,
            lines: [],
            notes: notes,
            includeRoughWorksBoost: roughBoost,
            oldFundBoost: oldFundBoost,
            region: region,
            savedScenarios: [],
            history: []
        )

        if case .edit(let existing) = mode {
            project.lines = existing.lines
            project.savedScenarios = existing.savedScenarios
            project.history = existing.history
        }

        var orderedPhases = phases.sorted(by: { $0.sortOrder < $1.sortOrder })
        for i in orderedPhases.indices {
            orderedPhases[i].sortOrder = i
        }
        project.phases = orderedPhases.isEmpty ? RenovationPhase.defaultPaymentSchedule() : orderedPhases

        let lines = BudgetCalculator.recalculate(project: project)
        project.applyRecalculatedLines(lines)
        return project
    }
}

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
            }
        }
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

        let lines = BudgetCalculator.recalculate(project: project)
        project.applyRecalculatedLines(lines)
        return project
    }
}

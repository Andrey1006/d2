import SwiftUI

struct PlannerView: View {
    @EnvironmentObject private var store: ProjectStore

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
    @State private var showResult = false
    @State private var showValidation = false
    @State private var validationMessage = ""

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    header

                    if store.activeProject == nil {
                        IBBCard {
                            Text("Select or create a project on the Projects tab.")
                                .foregroundStyle(AppColors.textSecondary)
                        }
                    } else {
                        inputs
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .padding(.bottom, 92)
            }
            .scrollIndicators(.hidden)

            if store.activeProject != nil {
                VStack(spacing: 0) {
                    IBBFloatingActionButton(title: "Save & recalculate", systemImage: "wand.and.stars") {
                        if saveAndRecalculate() {
                            showResult = true
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                }
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [AppColors.canvas.opacity(0), AppColors.canvas],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea(edges: .bottom)
                )
            }
        }
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle("Planner")
        .navigationBarTitleDisplayMode(.large)
        .onAppear(perform: syncFromStore)
        .onChange(of: store.activeProjectID) { _ in
            syncFromStore()
        }
        .alert("Check your input", isPresented: $showValidation, actions: {
            Button("OK", role: .cancel) {}
        }, message: {
            Text(validationMessage)
        })
        .sheet(isPresented: $showResult) {
            if let project = store.activeProject {
                NavigationStack {
                    CalculationResultView(project: project) {
                        showResult = false
                    }
                }
            }
        }
    }

    private var header: some View {
        IBBCard {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Inputs → model")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                    Text("Enter your details—the app splits the total across categories.")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(AppColors.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Spacer(minLength: 0)
                Text("💰")
                    .font(.system(size: 34))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var inputs: some View {
        VStack(spacing: 14) {
            IBBCard {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Basics")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    IBBTextField(title: "Project name", placeholder: "e.g. Kitchen", text: $name)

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

                    IBBLabeledControl(title: "Region") {
                        Picker("", selection: $region) {
                            ForEach(BudgetRegion.allCases) { r in
                                Text("\(r.title) (×\(String(format: "%.2f", r.costMultiplier)))").tag(r)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .tint(AppColors.deepBlue)
                    }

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

                    IBBLabeledControl(title: "Quality") {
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
                    Text("Cap & conditions")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    IBBTextField(
                        title: "Target budget",
                        placeholder: "Optional",
                        text: $capText,
                        keyboardType: .numberPad
                    )

                    VStack(alignment: .leading, spacing: 12) {
                        Toggle("Extra rough-in / demolition", isOn: $roughBoost)
                            .tint(AppColors.softBlue)
                        Toggle("Old building / unpredictable shell", isOn: $oldFundBoost)
                            .tint(AppColors.softBlue)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    IBBMultilineTextField(title: "Notes", placeholder: "Short project notes", text: $notes)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            IBBPrimaryButton("Show calculation result", systemImage: "chart.pie.fill") {
                if saveAndRecalculate() {
                    showResult = true
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func syncFromStore() {
        guard let p = store.activeProject else { return }
        name = p.name
        areaText = String(format: "%g", p.areaSquareMeters)
        spaceType = p.spaceType
        designStyle = p.designStyle
        quality = p.quality
        region = p.region
        if let cap = p.targetBudget {
            capText = NSDecimalNumber(decimal: cap).stringValue
        } else {
            capText = ""
        }
        notes = p.notes
        roughBoost = p.includeRoughWorksBoost
        oldFundBoost = p.oldFundBoost
    }

    @discardableResult
    private func saveAndRecalculate() -> Bool {
        guard var p = store.activeProject else { return false }

        switch InputValidation.validateAreaText(areaText) {
        case .failure(let err):
            validationMessage = err.localizedDescription
            showValidation = true
            return false
        case .success(let area):
            p.areaSquareMeters = max(area, 1)
        }

        switch InputValidation.validateOptionalBudgetText(capText) {
        case .failure(let err):
            validationMessage = err.localizedDescription
            showValidation = true
            return false
        case .success(let cap):
            p.targetBudget = cap
        }

        p.name = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? p.name : name.trimmingCharacters(in: .whitespacesAndNewlines)
        p.spaceType = spaceType
        p.designStyle = designStyle
        p.quality = quality
        p.region = region
        p.notes = notes
        p.includeRoughWorksBoost = roughBoost
        p.oldFundBoost = oldFundBoost

        store.upsert(p)
        store.recalculate(p.id)
        return true
    }
}

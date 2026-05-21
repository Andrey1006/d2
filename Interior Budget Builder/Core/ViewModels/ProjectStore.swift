import Combine
import Foundation
import SwiftUI

@MainActor
final class ProjectStore: ObservableObject {
    private let storageKeyV2 = "ibb.projects.v2"
    private let storageKeyV1 = "ibb.projects.v1"

    @Published private(set) var projects: [RenovationProject] = []
    @Published var activeProjectID: UUID?

    init() {
        load()
        if activeProjectID == nil {
            activeProjectID = projects.first?.id
        }
    }

    var activeProject: RenovationProject? {
        guard let id = activeProjectID else { return nil }
        return projects.first { $0.id == id }
    }

    func setActiveProject(_ id: UUID) {
        activeProjectID = id
    }

    func upsert(_ project: RenovationProject) {
        let existed = projects.contains { $0.id == project.id }
        if existed, let old = projects.first(where: { $0.id == project.id }) {
            var next = project
            if let diff = Self.diffMessage(from: old, to: next), !diff.isEmpty {
                Self.insertHistory(&next, message: "Updated: \(diff)", totalAfter: next.totalEffective)
            }
            if let idx = projects.firstIndex(where: { $0.id == next.id }) {
                projects[idx] = next
            }
        } else {
            var next = project
            Self.insertHistory(&next, message: "Project created", totalAfter: next.totalEffective)
            projects.insert(next, at: 0)
        }
        if activeProjectID == nil { activeProjectID = project.id }
        save()
    }

    func delete(_ id: UUID) {
        projects.removeAll { $0.id == id }
        if activeProjectID == id {
            activeProjectID = projects.first?.id
        }
        save()
    }

    func recalculate(_ id: UUID) {
        guard let idx = projects.firstIndex(where: { $0.id == id }) else { return }
        var project = projects[idx]
        let lines = BudgetCalculator.recalculate(project: project)
        project.applyRecalculatedLines(lines)
        let total = project.totalEffective
        Self.insertHistory(&project, message: "Model recalculated · total \(Self.formatDecimal(total))", totalAfter: total)
        projects[idx] = project
        save()
    }

    func updateLineManualAmount(projectID: UUID, category: BudgetCategory, amount: Decimal?) {
        guard let idx = projects.firstIndex(where: { $0.id == projectID }) else { return }
        var project = projects[idx]
        guard let lineIdx = project.lines.firstIndex(where: { $0.category == category }) else { return }
        project.lines[lineIdx].manualAmount = amount
        let total = project.totalEffective
        Self.insertHistory(
            &project,
            message: "Category “\(category.shortTitle)” edited · total \(Self.formatDecimal(total))",
            totalAfter: total
        )
        projects[idx] = project
        save()
    }

    func resetLineToCalculated(projectID: UUID, category: BudgetCategory) {
        updateLineManualAmount(projectID: projectID, category: category, amount: nil)
    }

    func resetAllManualAmounts(projectID: UUID) {
        guard let idx = projects.firstIndex(where: { $0.id == projectID }) else { return }
        var project = projects[idx]
        for i in project.lines.indices {
            project.lines[i].manualAmount = nil
        }
        let total = project.totalEffective
        Self.insertHistory(&project, message: "Manual amounts cleared · total \(Self.formatDecimal(total))", totalAfter: total)
        projects[idx] = project
        save()
    }

    func duplicate(projectID: UUID) {
        guard let p = projects.first(where: { $0.id == projectID }) else { return }
        var copy = p
        copy.id = UUID()
        copy.name = "Copy — \(p.name)"
        copy.history = []
        copy.savedScenarios = p.savedScenarios
        projects.insert(copy, at: 0)
        if let idx = projects.firstIndex(where: { $0.id == copy.id }) {
            Self.insertHistory(
                &projects[idx],
                message: "Created copy from “\(p.name)”",
                totalAfter: projects[idx].totalEffective
            )
        }
        save()
        recalculate(copy.id)
    }

    func saveScenario(projectID: UUID, name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard let idx = projects.firstIndex(where: { $0.id == projectID }) else { return }
        var project = projects[idx]
        let scenario = SavedBudgetScenario.snapshot(from: project, name: trimmed)
        project.savedScenarios.insert(scenario, at: 0)
        if project.savedScenarios.count > 25 {
            project.savedScenarios = Array(project.savedScenarios.prefix(25))
        }
        let total = project.totalEffective
        Self.insertHistory(&project, message: "Saved scenario “\(trimmed)” · total \(Self.formatDecimal(total))", totalAfter: total)
        projects[idx] = project
        save()
    }

    func applyTemplate(_ template: RenovationTemplate) {
        var project = RenovationProject(
            id: UUID(),
            name: template.suggestedProjectName,
            areaSquareMeters: template.areaSquareMeters,
            spaceType: template.spaceType,
            designStyle: template.designStyle,
            quality: template.quality,
            targetBudget: template.targetBudget,
            lines: [],
            notes: template.notesHint,
            includeRoughWorksBoost: template.includeRoughWorksBoost,
            oldFundBoost: template.oldFundBoost,
            region: template.region,
            savedScenarios: [],
            history: []
        )
        let lines = BudgetCalculator.recalculate(project: project)
        project.applyRecalculatedLines(lines)
        Self.insertHistory(&project, message: "Project from template “\(template.title)”", totalAfter: project.totalEffective)
        projects.insert(project, at: 0)
        activeProjectID = project.id
        save()
    }

    private func load() {
        let decoder = JSONDecoder()
        if let data = UserDefaults.standard.data(forKey: storageKeyV2) {
            do {
                projects = try decoder.decode([RenovationProject].self, from: data)
            } catch {
                projects = []
            }
            return
        }
        if let data = UserDefaults.standard.data(forKey: storageKeyV1) {
            do {
                let legacy = try decoder.decode([RenovationProjectLegacy].self, from: data)
                projects = legacy.map { $0.upgraded() }
                save()
                UserDefaults.standard.removeObject(forKey: storageKeyV1)
            } catch {
                projects = []
            }
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(projects)
            UserDefaults.standard.set(data, forKey: storageKeyV2)
        } catch {
        }
    }

    private static func insertHistory(_ project: inout RenovationProject, message: String, totalAfter: Decimal) {
        project.history.insert(BudgetHistoryEntry(message: message, totalAfter: totalAfter), at: 0)
        if project.history.count > 80 {
            project.history = Array(project.history.prefix(80))
        }
    }

    private static func formatDecimal(_ value: Decimal) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "en_US")
        f.maximumFractionDigits = 0
        return f.string(from: value as NSDecimalNumber) ?? "\(value)"
    }

    private static func formatArea(_ value: Double) -> String {
        String(format: "%g", value)
    }

    private static func diffMessage(from old: RenovationProject, to new: RenovationProject) -> String? {
        var parts: [String] = []
        if old.name != new.name {
            parts.append("name")
        }
        if old.areaSquareMeters != new.areaSquareMeters {
            parts.append("area \(Self.formatArea(old.areaSquareMeters)) → \(Self.formatArea(new.areaSquareMeters)) m²")
        }
        if old.spaceType != new.spaceType {
            parts.append("type “\(new.spaceType.title)”")
        }
        if old.designStyle != new.designStyle {
            parts.append("style “\(new.designStyle.title)”")
        }
        if old.quality != new.quality {
            parts.append("quality “\(new.quality.title)”")
        }
        if old.region != new.region {
            parts.append("region “\(new.region.title)”")
        }
        if old.targetBudget != new.targetBudget {
            parts.append("budget cap")
        }
        if old.notes != new.notes {
            parts.append("notes")
        }
        if old.includeRoughWorksBoost != new.includeRoughWorksBoost {
            parts.append("rough-in boost")
        }
        if old.oldFundBoost != new.oldFundBoost {
            parts.append("old building")
        }
        if Self.phasesFingerprint(old.phases) != Self.phasesFingerprint(new.phases) {
            parts.append("payment phases")
        }
        guard !parts.isEmpty else { return nil }
        return parts.joined(separator: ", ")
    }

    private static func phasesFingerprint(_ phases: [RenovationPhase]) -> String {
        phases
            .sorted(by: { $0.sortOrder < $1.sortOrder })
            .map { "\($0.title)|\(String(format: "%.2f", $0.percentOfTotal))" }
            .joined(separator: ";")
    }
}

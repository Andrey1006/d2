import Foundation

enum InsightEngine {
    static func quickTips(for project: RenovationProject) -> [String] {
        var tips: [String] = []

        if project.targetBudget != nil {
            let status = BudgetStatusEvaluator.status(total: project.totalEffective, cap: project.targetBudget)
            switch status {
            case .over:
                tips.append("Overruns often hide in furniture and finishes: lock priorities and temporarily trim secondary categories.")
            case .tight:
                tips.append("You are close to the cap: keep 8–12% contingency for unknowns—it saves the budget during finish-out.")
            case .balanced:
                tips.append("Good balance: document a “no change without recalc” list so small tweaks do not inflate cost.")
            case .under:
                tips.append("You have headroom: you can upgrade quality in one or two key categories (lighting/appliances) without overloading the whole job.")
            }
        } else {
            tips.append("Set a budget cap in the planner—overspend status and tips become more meaningful.")
        }

        if project.spaceType == .bathroom || project.spaceType == .kitchen {
            tips.append("For wet rooms, budget MEP and related work separately—fewer surprises at install time.")
        }

        if project.oldFundBoost {
            tips.append("Older buildings often add hidden wall/slab work: keep contingency and document demolition scope in writing.")
        }

        if project.quality == .premium {
            tips.append("Premium tiers are sensitive to lead times and approvals: align procurement to avoid paying for idle time.")
        }

        if project.region != .baseline {
            tips.append("For region “\(project.region.title)” the model uses factor ×\(String(format: "%.2f", project.region.costMultiplier))—recalculate if the city changes.")
        }

        if tips.count < 3 {
            tips.append("Recalculate weekly after changes—charts and status stay honest and up to date.")
        }

        return Array(tips.prefix(6))
    }

    static func mistakes() -> [(title: String, detail: String)] {
        [
            ("Mixing wants with the must-do minimum", "Close out MEP and base finishes first, then add decor—otherwise hidden-work quality suffers."),
            ("Skipping contingency", "8–12% contingency is normal practice. Without it, any estimate slip becomes a crisis."),
            ("Buying everything early with no storage plan", "Early buys can save money but need space and proper storage—budget logistics."),
            ("Changing decisions after work starts", "Rework costs more than it looks: lock specs and tolerances before major milestones.")
        ]
    }

    static func checklist() -> [String] {
        [
            "Survey and furniture layout",
            "MEP: electrical / plumbing / ventilation",
            "Align materials and delivery dates",
            "Payment and milestone calendar",
            "Contingency for unknowns",
            "Punch-list walkthrough"
        ]
    }
}

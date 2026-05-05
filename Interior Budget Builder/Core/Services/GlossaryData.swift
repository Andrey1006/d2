import Foundation

struct GlossaryEntry: Identifiable, Equatable {
    var id: String { term }
    var term: String
    var definition: String
}

enum GlossaryData {
    static let entries: [GlossaryEntry] = [
        GlossaryEntry(term: "Finish work", definition: "The final layer: plaster/skim for paint or wallpaper, floor finishes, baseboards—excluding large loose furniture."),
        GlossaryEntry(term: "Rough-in finishes", definition: "Substrate prep, screed, plaster to guides, priming—everything hidden under the final finish."),
        GlossaryEntry(term: "MEP systems", definition: "Electrical, plumbing, ventilation, low-voltage. Often drives extra work once chases are opened."),
        GlossaryEntry(term: "Hidden work", definition: "What appears after demolition: relocating outlets, reinforcing substrates, pipe replacements, local slab repairs."),
        GlossaryEntry(term: "Budget contingency", definition: "A separate 8–15% allowance for unknowns. Without it, any schedule slip turns into overspend."),
        GlossaryEntry(term: "Site supervision", definition: "Checking execution against the design: walkthroughs, documenting deviations, approving material substitutions."),
        GlossaryEntry(term: "Specification", definition: "A list of materials and items with SKUs, quantities, and tolerances. Reduces “swapped without approval” risk."),
        GlossaryEntry(term: "Lump-sum estimate", definition: "Fixed scope and unit prices; changes go through addenda."),
        GlossaryEntry(term: "Measured estimate", definition: "Payment by completed quantity; agree units of measure and consumption norms up front."),
        GlossaryEntry(term: "Demolition", definition: "Removing old finishes and structures. Affects dust, debris removal, and substrate prep."),
        GlossaryEntry(term: "Soft costs", definition: "Logistics, hoisting, storage, security, temp facilities, furniture protection—easy to underestimate."),
        GlossaryEntry(term: "Rough-in phase", definition: "Work before finishes: partitions, chases, screed, rough MEP routing."),
        GlossaryEntry(term: "Finish-out phase", definition: "Installing finish materials, fixtures, sanitary fittings, final paint."),
        GlossaryEntry(term: "Electrical scope", definition: "Number of circuits, RCDs/breakers, cable sizes. Grows with outlets and smart-home loads."),
        GlossaryEntry(term: "Wet room", definition: "Kitchen or bath—areas with stricter waterproofing and water/drain routing.")
    ]
}

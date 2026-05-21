import SwiftUI

struct ExportSummaryView: View {
    let project: RenovationProject

    @Environment(\.dismiss) private var dismiss

    @State private var pdfURL: URL?
    @State private var pdfError: String?
    @State private var showPdfError = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    IBBCard {
                        Text(ExportSummaryView.makePlainText(project: project))
                            .font(.footnote)
                            .foregroundStyle(AppColors.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    }

                    IBBPrimaryButton("Generate PDF", systemImage: "doc.richtext") {
                        generatePDF()
                    }

                    if let url = pdfURL {
                        ShareLink(item: url) {
                            Label("Share PDF", systemImage: "square.and.arrow.up")
                                .font(.headline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .foregroundStyle(Color.white)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(AppGradients.budget)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
            }
            .scrollIndicators(.hidden)
            .background(AppColors.canvas.ignoresSafeArea())
            .navigationTitle("Export")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    ShareLink(item: ExportSummaryView.makePlainText(project: project)) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .alert("Could not create PDF", isPresented: $showPdfError, actions: {
                Button("OK", role: .cancel) {}
            }, message: {
                Text(pdfError ?? "")
            })
        }
    }

    private func generatePDF() {
        do {
            pdfURL = try PDFBudgetExporter.makeTemporaryPDFURL(project: project)
            pdfError = nil
        } catch {
            pdfError = error.localizedDescription
            showPdfError = true
        }
    }

    static func makePlainText(project: RenovationProject) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = AppCurrency.code
        f.locale = Locale(identifier: "en_US")
        f.maximumFractionDigits = 0

        func money(_ d: Decimal) -> String {
            f.string(from: d as NSDecimalNumber) ?? "\(d)"
        }

        var lines: [String] = []
        lines.append("Towdler Interior — summary")
        lines.append("Project: \(project.name)")
        lines.append("Area: \(Int(project.areaSquareMeters)) m²")
        lines.append("Region: \(project.region.title) (factor ×\(String(format: "%.2f", project.region.costMultiplier)))")
        lines.append("Type: \(project.spaceType.title)")
        lines.append("Style: \(project.designStyle.title)")
        lines.append("Quality: \(project.quality.title)")
        if let cap = project.targetBudget {
            lines.append("Cap: \(money(cap))")
        }
        lines.append("Total: \(money(project.totalEffective))")
        lines.append("")
        lines.append("Categories:")
        for line in project.lines.sorted(by: { $0.category.rawValue < $1.category.rawValue }) {
            lines.append("- \(line.category.title): \(money(line.effectiveAmount))")
        }
        lines.append("")
        lines.append("Payment phases (% of total → amount):")
        let totalEff = project.totalEffective
        for phase in project.sortedPhases {
            let amt = RenovationPhase.paymentAmount(for: phase, total: totalEff)
            let note = phase.note.trimmingCharacters(in: .whitespacesAndNewlines)
            let noteSuffix = note.isEmpty ? "" : " — \(note)"
            lines.append("- \(phase.title): \(Int(phase.percentOfTotal.rounded()))% → \(money(amt))\(noteSuffix)")
        }
        lines.append("(Phase percents sum: \(Int(RenovationPhase.percentSum(project.phases).rounded()))%.)")
        return lines.joined(separator: "\n")
    }
}

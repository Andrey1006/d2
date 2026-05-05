import UIKit

enum PDFBudgetExporter {
    private static let charsPerPageEstimate = 2_800

    static func makeTemporaryPDFURL(project: RenovationProject) throws -> URL {
        let plain = ExportSummaryView.makePlainText(project: project)
        let pages = paginate(plain)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("InteriorBudget-\(project.id.uuidString.prefix(8)).pdf")

        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)
        let margin: CGFloat = 44
        let textRect = pageRect.insetBy(dx: margin, dy: margin)

        let bodyAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: UIColor(red: 0.1, green: 0.17, blue: 0.24, alpha: 1)
        ]

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        let data = renderer.pdfData { context in
            for body in pages {
                context.beginPage()
                let attr = NSAttributedString(string: body, attributes: bodyAttributes)
                attr.draw(in: textRect)
            }
        }

        try data.write(to: url, options: .atomic)
        return url
    }

    private static func paginate(_ plain: String) -> [String] {
        guard plain.count > charsPerPageEstimate else { return [plain] }
        var chunks: [String] = []
        var current = ""
        for line in plain.split(separator: "\n", omittingEmptySubsequences: false) {
            let lineStr = line == "\n" ? "\n" : String(line) + "\n"
            if current.count + lineStr.count > charsPerPageEstimate, !current.isEmpty {
                chunks.append(current)
                current = lineStr
            } else {
                current.append(lineStr)
            }
        }
        if !current.isEmpty { chunks.append(current) }
        return chunks.isEmpty ? [plain] : chunks
    }
}

import SwiftUI

struct GlossaryView: View {
    @State private var query: String = ""

    private var filtered: [GlossaryEntry] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return GlossaryData.entries }
        return GlossaryData.entries.filter {
            $0.term.lowercased().contains(q) || $0.definition.lowercased().contains(q)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(filtered) { entry in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(entry.term)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(AppColors.textPrimary)
                        Text(entry.definition)
                            .font(.subheadline)
                            .foregroundStyle(AppColors.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(Color.white.opacity(0.92))
                            .overlay(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .stroke(AppColors.borderSubtle, lineWidth: 1)
                            )
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .scrollIndicators(.hidden)
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle("Glossary")
        .searchable(text: $query, prompt: "Search terms")
        .ibbHidesTabBarWhenPushed()
    }
}

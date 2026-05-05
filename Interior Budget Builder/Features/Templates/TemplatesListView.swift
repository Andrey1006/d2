import SwiftUI

struct TemplatesListView: View {
    @EnvironmentObject private var store: ProjectStore
    @Environment(\.dismiss) private var dismiss
    @State private var pendingTemplate: RenovationTemplate?
    @State private var showConfirm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("A template creates a new project with prefilled inputs and a recalculated model. Existing projects are not removed.")
                    .font(.footnote)
                    .foregroundStyle(AppColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(RenovationTemplate.library) { template in
                    Button {
                        pendingTemplate = template
                        showConfirm = true
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(template.title)
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(AppColors.textPrimary)
                            Text(template.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(AppColors.textSecondary)
                            Text("\(Int(template.areaSquareMeters)) m² · \(template.spaceType.title) · \(template.designStyle.title)")
                                .font(.caption)
                                .foregroundStyle(AppColors.textSecondary)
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
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .scrollIndicators(.hidden)
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle("Templates")
        .navigationBarTitleDisplayMode(.inline)
        .ibbHidesTabBarWhenPushed()
        .alert("Create project from template?", isPresented: $showConfirm, actions: {
            Button("Create") {
                if let t = pendingTemplate {
                    store.applyTemplate(t)
                    pendingTemplate = nil
                    dismiss()
                }
            }
            Button("Cancel", role: .cancel) {
                pendingTemplate = nil
            }
        }, message: {
            Text(pendingTemplate.map { "Project “\($0.suggestedProjectName)” will be created and set as active." } ?? "")
        })
    }
}

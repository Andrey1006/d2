import SwiftUI

struct BudgetHistoryView: View {
    @EnvironmentObject private var store: ProjectStore
    @Environment(\.dismiss) private var dismiss
    @State private var projectID: UUID?

    private var selectedProject: RenovationProject? {
        let id = projectID ?? store.activeProjectID ?? store.projects.first?.id
        return store.projects.first { $0.id == id }
    }

    private static let df: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if store.projects.isEmpty {
                EmptyStateView(
                    title: "No projects",
                    systemImage: "clock.arrow.circlepath",
                    description: "History appears after you create a project and run recalculations."
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            } else {
                IBBCard {
                    IBBLabeledControl(title: "Project") {
                        Picker("", selection: $projectID) {
                            ForEach(store.projects) { p in
                                Text(p.name).tag(Optional(p.id))
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .tint(AppColors.deepBlue)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .onAppear {
                    if projectID == nil {
                        projectID = store.activeProjectID ?? store.projects.first?.id
                    }
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        if let entries = selectedProject?.history, !entries.isEmpty {
                            ForEach(entries) { entry in
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(Self.df.string(from: entry.date))
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(AppColors.textSecondary)
                                    Text(entry.message)
                                        .font(.subheadline)
                                        .foregroundStyle(AppColors.textPrimary)
                                        .fixedSize(horizontal: false, vertical: true)
                                    MoneyText(value: entry.totalAfter)
                                        .font(.footnote.weight(.bold))
                                        .foregroundStyle(AppColors.amber)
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
                        } else {
                            Text("No entries yet—change inputs or run a recalculation.")
                                .foregroundStyle(AppColors.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 8)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                }
                .scrollIndicators(.hidden)
            }
        }
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle("History")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") { dismiss() }
            }
        }
    }
}

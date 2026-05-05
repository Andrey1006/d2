import SwiftUI

struct ProjectsListView: View {
    @EnvironmentObject private var store: ProjectStore
    @State private var showNew = false
    @State private var editingProject: RenovationProject?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("All projects")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(store.projects) { project in
                    ProjectRow(
                        project: project,
                        isActive: project.id == store.activeProjectID,
                        onSelect: { store.setActiveProject(project.id) },
                        onEdit: { editingProject = project },
                        onDuplicate: { store.duplicate(projectID: project.id) },
                        onDelete: { store.delete(project.id) }
                    )
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(Color.white.opacity(0.92))
                            .overlay(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .stroke(AppColors.borderSubtle, lineWidth: 1)
                            )
                    )
                    .shadow(color: AppColors.deepBlue.opacity(0.06), radius: 14, x: 0, y: 8)
                }

                Text("The active project is used on Home, Planner, and Budget.")
                    .font(.footnote)
                    .foregroundStyle(AppColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .scrollIndicators(.hidden)
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle("Projects")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                NavigationLink {
                    TemplatesListView()
                } label: {
                    Image(systemName: "square.grid.3x3.fill")
                        .foregroundStyle(AppColors.deepBlue)
                }
                .accessibilityLabel("Templates")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showNew = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(AppColors.deepBlue)
                }
                .accessibilityLabel("New project")
            }
        }
        .sheet(isPresented: $showNew) {
            NavigationStack {
                ProjectEditorView(mode: .create) { project in
                    store.upsert(project)
                    store.recalculate(project.id)
                    store.setActiveProject(project.id)
                    showNew = false
                }
            }
        }
        .sheet(item: $editingProject) { project in
            NavigationStack {
                ProjectEditorView(mode: .edit(project)) { updated in
                    store.upsert(updated)
                    store.recalculate(updated.id)
                    editingProject = nil
                }
            }
        }
    }
}

private struct ProjectRow: View {
    let project: RenovationProject
    let isActive: Bool
    let onSelect: () -> Void
    let onEdit: () -> Void
    let onDuplicate: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: onSelect) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(project.name)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(AppColors.textPrimary)
                        if isActive {
                            Text("Active")
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(AppColors.softBlue.opacity(0.18)))
                                .foregroundStyle(AppColors.deepBlue)
                        }
                    }

                    Text("\(Int(project.areaSquareMeters)) m² · \(project.spaceType.title)")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.textSecondary)

                    MoneyText(value: project.totalEffective)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppColors.amber)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            VStack(spacing: 10) {
                Button(action: onDuplicate) {
                    Image(systemName: "doc.on.doc.fill")
                        .font(.title3)
                        .foregroundStyle(AppColors.gold)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Duplicate project")

                Button(action: onEdit) {
                    Image(systemName: "pencil.circle.fill")
                        .font(.title3)
                        .foregroundStyle(AppColors.softBlue)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Edit project")

                Button(action: onDelete) {
                    Image(systemName: "trash.circle.fill")
                        .font(.title3)
                        .foregroundStyle(AppColors.danger)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Delete project")
            }
        }
    }
}

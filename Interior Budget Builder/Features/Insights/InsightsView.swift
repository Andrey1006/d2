import SwiftUI

struct InsightsView: View {
    @EnvironmentObject private var store: ProjectStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                IBBCard {
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Insights")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppColors.textSecondary)
                            Text("Fewer surprises—more control")
                                .font(.title3.weight(.bold))
                                .foregroundStyle(AppColors.textPrimary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Spacer(minLength: 8)
                        Text("💡")
                            .font(.system(size: 34))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Reference & tools")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        NavigationLink {
                            GlossaryView()
                        } label: {
                            HStack {
                                Label("Glossary", systemImage: "book.fill")
                                    .foregroundStyle(AppColors.textPrimary)
                                Spacer(minLength: 8)
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(AppColors.textSecondary.opacity(0.35))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        NavigationLink {
                            HiddenCostsCalculatorView()
                        } label: {
                            HStack {
                                Label("Hidden costs", systemImage: "plus.rectangle.on.rectangle.fill")
                                    .foregroundStyle(AppColors.textPrimary)
                                Spacer(minLength: 8)
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(AppColors.textSecondary.opacity(0.35))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                if let project = store.activeProject {
                    IBBCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("For your current project")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppColors.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            ForEach(Array(InsightEngine.quickTips(for: project).enumerated()), id: \.offset) { _, tip in
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: "sparkle.magnifyingglass")
                                        .foregroundStyle(AppColors.amber)
                                    Text(tip)
                                        .font(.footnote)
                                        .foregroundStyle(AppColors.textPrimary)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                Divider()
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Common mistakes")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        ForEach(Array(InsightEngine.mistakes().enumerated()), id: \.offset) { _, item in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(item.title)
                                    .font(.headline.weight(.semibold))
                                    .foregroundStyle(AppColors.textPrimary)
                                Text(item.detail)
                                    .font(.footnote)
                                    .foregroundStyle(AppColors.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 6)
                            Divider()
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                IBBCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Phase checklist")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppColors.textSecondary)
                            Spacer(minLength: 8)
                            Text("✅")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(Array(InsightEngine.checklist().enumerated()), id: \.offset) { idx, step in
                                HStack(alignment: .top, spacing: 10) {
                                    Text("\(idx + 1)")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(Color.white)
                                        .frame(width: 22, height: 22)
                                        .background(Circle().fill(AppGradients.structure))
                                    Text(step)
                                        .font(.footnote)
                                        .foregroundStyle(AppColors.textPrimary)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .scrollIndicators(.hidden)
        .background(AppColors.canvas.ignoresSafeArea())
        .navigationTitle("Insights")
        .navigationBarTitleDisplayMode(.large)
    }
}

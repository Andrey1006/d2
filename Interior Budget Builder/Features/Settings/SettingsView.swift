import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.dismiss) private var dismiss
    @State private var isPrivacyPolicyPresented = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    IBBCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Onboarding")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppColors.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Button {
                                settings.hasCompletedOnboarding = false
                                dismiss()
                            } label: {
                                Text("Show onboarding again")
                                    .font(.headline.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .foregroundStyle(Color.white)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .fill(AppGradients.structure)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    IBBCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("About")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppColors.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            LabeledContent("Version", value: "1.0")
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text("Towdler Interior—local estimates and projects on your device.")
                                .font(.footnote)
                                .foregroundStyle(AppColors.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            Button {
                                isPrivacyPolicyPresented = true
                            } label: {
                                HStack(spacing: 10) {
                                    Text("Privacy Policy")
                                        .font(.callout.weight(.semibold))
                                        .foregroundStyle(AppColors.textPrimary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.footnote.weight(.semibold))
                                        .foregroundStyle(AppColors.textSecondary)
                                }
                                .contentShape(Rectangle())
                                .padding(.vertical, 6)
                            }
                            .buttonStyle(.plain)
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
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .sheet(isPresented: $isPrivacyPolicyPresented) {
            PrivacyPolicySheet(url: AppLinks.privacyPolicy)
        }
    }
}

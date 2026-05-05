import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void

    @State private var page = 0

    private let pages: [(String, String, String)] = [
        ("🏠", "From idea to numbers", "Enter room parameters and get a realistic estimate split by category."),
        ("📊", "See the load", "Spot where the budget runs hot and where you have room—without spreadsheets."),
        ("💡", "Fewer classic mistakes", "Tips and checklists help you plan for hidden costs early."),
        ("💰", "Scenarios & overrides", "Save projects, tweak category amounts, and recalculate the model.")
    ]

    var body: some View {
        ZStack {
            AppColors.canvas.ignoresSafeArea()

            VStack(spacing: 18) {
                HStack {
                    Spacer()
                    Button("Skip") { onFinish() }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.softBlue)
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)

                TabView(selection: $page) {
                    ForEach(pages.indices, id: \.self) { idx in
                        IBBCard {
                            VStack(alignment: .leading, spacing: 14) {
                                Text(pages[idx].0)
                                    .font(.system(size: 44))
                                Text(pages[idx].1)
                                    .font(.title2.weight(.bold))
                                    .foregroundStyle(AppColors.textPrimary)
                                Text(pages[idx].2)
                                    .font(.body)
                                    .foregroundStyle(AppColors.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 18)
                        .tag(idx)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))

                IBBPrimaryButton(page == pages.count - 1 ? "Get started" : "Next", systemImage: "arrow.right.circle.fill") {
                    if page == pages.count - 1 {
                        onFinish()
                    } else {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.88)) {
                            page += 1
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 10)
            }
        }
    }
}

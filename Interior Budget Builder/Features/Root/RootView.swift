import SwiftUI

struct RootView: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var showOnboarding = false

    var body: some View {
        MainTabView()
            .onAppear {
                showOnboarding = !settings.hasCompletedOnboarding
            }
            .onChange(of: settings.hasCompletedOnboarding) { completed in
                if !completed {
                    showOnboarding = true
                }
            }
            .fullScreenCover(isPresented: $showOnboarding) {
                OnboardingView {
                    settings.hasCompletedOnboarding = true
                    showOnboarding = false
                }
            }
    }
}

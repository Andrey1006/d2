import SwiftUI

struct RootView: View {
    @StateObject private var projectStore = ProjectStore()
    @StateObject private var appSettings = AppSettings()
    
    @AppStorage("appMode") private var appMode: String = "unknown"
    @AppStorage("saved") private var savedUrl: String = ""
    @AppStorage("expiryDate") private var expiryDate: Int = 0
    @AppStorage("lastNotificationRequest") private var lastNotificationRequest: Double = 0
    @State private var showNotificationRequest = false
    
    @State private var showOnboarding = false
    @State private var visibility = false
    @State private var isLoading = true
    @State private var pushUrl: String? = nil

    var body: some View {
        ZStack {
            if isLoading {
                ZStack {
                    Color.black.ignoresSafeArea()
                    Image("splash")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .ignoresSafeArea()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                }
            } else {
                if visibility {
                    WebContentView(targetUrl: pushUrl ?? savedUrl)
                        .background(Color.black.ignoresSafeArea())
                } else {
                    MainTabView()
                        .environmentObject(projectStore)
                        .environmentObject(appSettings)
                        .onAppear {
                            showOnboarding = !appSettings.hasCompletedOnboarding
                        }
                        .onChange(of: appSettings.hasCompletedOnboarding) { _, completed in
                            if !completed {
                                showOnboarding = true
                            }
                        }
                        .fullScreenCover(isPresented: $showOnboarding) {
                            OnboardingView {
                                appSettings.hasCompletedOnboarding = true
                                showOnboarding = false
                            }
                        }
                }
            }
        }
        .fullScreenCover(isPresented: $showNotificationRequest) {
            NotificationRequestView() {
                showNotificationRequest = false
                setMode(isWebView: true)
            }
        }
        .onAppear(perform: handleAppLaunch)
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("PushURLReceived"))) { notification in
            if let url = notification.object as? String {
                self.pushUrl = url
                self.visibility = true
            }
        }
    }
    
    private var isReadyForNotificationRequest: Bool {
        let currentTime = Date().timeIntervalSince1970
        return (currentTime - lastNotificationRequest) >= 259200
    }
    
    private func checkNotificationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                if settings.authorizationStatus == .notDetermined && isReadyForNotificationRequest {
                    self.showNotificationRequest = true
                } else {
                    setMode(isWebView: true)
                }
            }
        }
    }
    
    private func handleAppLaunch() {
        if appMode == "fantik" {
            setMode(isWebView: false)
        } else if appMode == "main" {
            loadConfig()
        } else {
            waitForAppsFlyer()
        }
    }
    
    private func waitForAppsFlyer() {
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { timer in
            if UserDefaults.standard.bool(forKey: "recieved") {
                timer.invalidate()
                loadConfig()
            }
        }
    }
    
    private func loadConfig() {
        Task {
            let response = await ConfigManager.shared.fetchConfig()

            if let response = response, response.ok, let url = response.url {
                self.savedUrl = url
                self.expiryDate = response.expires ?? 0
                self.appMode = "main"
            } else if self.savedUrl.isEmpty {
                self.appMode = "fantik"
                setMode(isWebView: false)
                return
            }

            checkNotificationStatus()
        }
    }
    
    private func setMode(isWebView: Bool) {
        self.visibility = isWebView
        self.isLoading = false
    }
}

import SwiftUI

@main
struct InteriorBudgetBuilderApp: App {
    @StateObject private var projectStore = ProjectStore()
    @StateObject private var appSettings = AppSettings()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(projectStore)
                .environmentObject(appSettings)
        }
    }
}

import SwiftUI

private enum AppTab: Hashable {
    case home
    case projects
    case planner
    case budget
    case insights
}

struct MainTabView: View {
    @State private var tab: AppTab = .home

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack {
                HomeView {
                    tab = .planner
                }
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            .tag(AppTab.home)

            NavigationStack {
                ProjectsListView()
            }
            .tabItem { Label("Projects", systemImage: "square.grid.2x2.fill") }
            .tag(AppTab.projects)

            NavigationStack {
                PlannerView()
            }
            .tabItem { Label("Planner", systemImage: "slider.horizontal.3") }
            .tag(AppTab.planner)

            NavigationStack {
                BudgetView()
            }
            .tabItem { Label("Budget", systemImage: "creditcard.fill") }
            .tag(AppTab.budget)

            NavigationStack {
                InsightsView()
            }
            .tabItem { Label("Insights", systemImage: "lightbulb.fill") }
            .tag(AppTab.insights)
        }
        .tint(AppColors.softBlue)
    }
}

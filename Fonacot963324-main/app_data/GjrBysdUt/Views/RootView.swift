import SwiftUI

struct RootView: View {
    @StateObject private var appState = AppState()

    var body: some View {
        TabView {
            NavigationStack {
                DashboardView()
            }
            .tabItem {
                Image(systemName: "square.grid.2x2")
                Text("Dashboard")
            }

            NavigationStack {
                InsightsView()
            }
            .tabItem {
                Image(systemName: "chart.line.uptrend.xyaxis")
                Text("Insights")
            }
        }
        .tint(AppColor.accentPrimary)
        .environmentObject(appState)
    }
}

#Preview {
    RootView()
}

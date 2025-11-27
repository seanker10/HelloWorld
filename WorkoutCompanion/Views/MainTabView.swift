import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            WeeklyPlannerView()
                .tabItem {
                    Label("Plan", systemImage: "calendar")
                }
                .tag(0)

            ActiveWorkoutView()
                .tabItem {
                    Label("Workout", systemImage: "figure.strengthtraining.traditional")
                }
                .tag(1)

            CalendarView()
                .tabItem {
                    Label("History", systemImage: "calendar.badge.clock")
                }
                .tag(2)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
                .tag(3)
        }
        .accentColor(.orange)
    }
}

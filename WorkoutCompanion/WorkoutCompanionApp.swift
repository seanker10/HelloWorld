import SwiftUI
import SwiftData

@main
struct WorkoutCompanionApp: App {
    @StateObject private var authManager = AuthenticationManager()
    @StateObject private var healthKitManager = HealthKitManager()

    var body: some Scene {
        WindowGroup {
            if authManager.isAuthenticated {
                MainTabView()
                    .environmentObject(authManager)
                    .environmentObject(healthKitManager)
                    .modelContainer(for: [
                        User.self,
                        Workout.self,
                        Exercise.self,
                        WorkoutLog.self,
                        WorkoutTemplate.self,
                        ExerciseLog.self
                    ])
            } else {
                AuthenticationView()
                    .environmentObject(authManager)
            }
        }
    }
}

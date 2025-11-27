import SwiftUI
import SwiftData

struct ProfileView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var healthKitManager: HealthKitManager
    @Environment(\.modelContext) private var modelContext
    @Query private var workoutLogs: [WorkoutLog]

    @State private var showingSignOutAlert = false

    private var totalWorkouts: Int {
        workoutLogs.count
    }

    private var totalDuration: Int {
        workoutLogs.reduce(0) { $0 + $1.duration }
    }

    private var totalCalories: Int {
        workoutLogs.compactMap { $0.caloriesBurned }.reduce(0, +)
    }

    private var currentWeekWorkouts: Int {
        let calendar = Calendar.current
        let now = Date()
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)) else {
            return 0
        }

        return workoutLogs.filter { $0.date >= weekStart }.count
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile header
                    profileHeader

                    // Stats
                    statsSection

                    // Settings
                    settingsSection
                }
                .padding()
            }
            .navigationTitle("Profile")
        }
    }

    private var profileHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.orange)

            Text(authManager.currentUser?.name ?? "User")
                .font(.title2)
                .fontWeight(.bold)

            Text(authManager.currentUser?.email ?? "")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(16)
    }

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Stats")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                MiniStatCard(
                    icon: "flame.fill",
                    value: "\(totalWorkouts)",
                    label: "Total Workouts",
                    color: .orange
                )

                MiniStatCard(
                    icon: "clock.fill",
                    value: "\(totalDuration / 60)h",
                    label: "Total Time",
                    color: .blue
                )

                MiniStatCard(
                    icon: "bolt.fill",
                    value: "\(currentWeekWorkouts)",
                    label: "This Week",
                    color: .green
                )

                if totalCalories > 0 {
                    MiniStatCard(
                        icon: "flame.circle.fill",
                        value: "\(totalCalories / 1000)k",
                        label: "Calories Burned",
                        color: .red
                    )
                }
            }

            // Workout breakdown
            workoutBreakdownSection
        }
    }

    private var workoutBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Workout Types")
                .font(.subheadline)
                .fontWeight(.semibold)

            let workoutTypeCounts = Dictionary(grouping: workoutLogs, by: { $0.workoutType })
                .mapValues { $0.count }
                .sorted { $0.value > $1.value }

            ForEach(workoutTypeCounts, id: \.key) { type, count in
                HStack {
                    Text(type.rawValue)
                        .font(.subheadline)

                    Spacer()

                    Text("\(count)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.orange)
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Settings")
                .font(.headline)

            VStack(spacing: 0) {
                SettingsRow(
                    icon: "heart.fill",
                    title: "Apple Health",
                    subtitle: healthKitManager.isAuthorized ? "Connected" : "Not connected",
                    iconColor: .red
                ) {
                    Task {
                        await healthKitManager.requestAuthorization()
                    }
                }

                Divider()
                    .padding(.leading, 50)

                SettingsRow(
                    icon: "applewatch",
                    title: "Apple Watch",
                    subtitle: "Sync workouts",
                    iconColor: .black
                ) {
                    // Handle Apple Watch sync
                }

                Divider()
                    .padding(.leading, 50)

                SettingsRow(
                    icon: "arrow.right.square.fill",
                    title: "Sign Out",
                    subtitle: nil,
                    iconColor: .orange
                ) {
                    showingSignOutAlert = true
                }
            }
            .background(Color.gray.opacity(0.05))
            .cornerRadius(12)
        }
        .alert("Sign Out", isPresented: $showingSignOutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Sign Out", role: .destructive) {
                authManager.signOut()
            }
        } message: {
            Text("Are you sure you want to sign out?")
        }
    }
}

struct MiniStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            Text(value)
                .font(.title3)
                .fontWeight(.bold)

            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String?
    let iconColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(iconColor)
                    .frame(width: 30)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body)
                        .foregroundColor(.primary)

                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
    }
}

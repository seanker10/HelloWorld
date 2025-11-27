import SwiftUI

struct WorkoutLogDetailView: View {
    let workoutLog: WorkoutLog

    private var exerciseLogs: [ExerciseLog] {
        (workoutLog.exerciseLogs ?? []).sorted { $0.orderIndex < $1.orderIndex }
    }

    private var totalSets: Int {
        exerciseLogs.reduce(0) { $0 + $1.sets.count }
    }

    private var completedSets: Int {
        exerciseLogs.reduce(0) { total, log in
            total + log.sets.filter { $0.completed }.count
        }
    }

    private var totalVolume: Double {
        exerciseLogs.reduce(0.0) { total, log in
            total + log.sets.reduce(0.0) { setTotal, set in
                setTotal + (set.weight ?? 0) * Double(set.reps)
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                headerSection

                // Stats
                statsSection

                // Exercise logs
                if !exerciseLogs.isEmpty {
                    exerciseLogsSection
                }

                // Notes
                if let notes = workoutLog.notes {
                    notesSection(notes)
                }
            }
            .padding()
        }
        .navigationTitle("Workout Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(workoutLog.workoutName)
                    .font(.title)
                    .fontWeight(.bold)

                Spacer()

                if workoutLog.isFromAppleWatch {
                    Image(systemName: "applewatch")
                        .font(.title2)
                        .foregroundColor(.orange)
                }
            }

            Text(workoutLog.date, format: .dateTime.month().day().year().hour().minute())
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack {
                Label(workoutLog.workoutType.rawValue, systemImage: workoutIcon)
                    .font(.subheadline)
                    .foregroundColor(.orange)

                Text("•")
                    .foregroundColor(.secondary)

                Text(workoutLog.focusArea.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
    }

    private var statsSection: some View {
        VStack(spacing: 16) {
            Text("Workout Stats")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                StatCard(title: "Duration", value: "\(workoutLog.duration)", unit: "min", icon: "clock")
                StatCard(title: "Completed Sets", value: "\(completedSets)/\(totalSets)", unit: "sets", icon: "checkmark.circle")

                if let calories = workoutLog.caloriesBurned {
                    StatCard(title: "Calories", value: "\(calories)", unit: "kcal", icon: "flame")
                }

                if let hr = workoutLog.heartRateAverage {
                    StatCard(title: "Avg Heart Rate", value: "\(hr)", unit: "bpm", icon: "heart")
                }

                if totalVolume > 0 {
                    StatCard(title: "Total Volume", value: String(format: "%.0f", totalVolume), unit: "lbs", icon: "scalemass")
                }

                StatCard(title: "Exercises", value: "\(exerciseLogs.count)", unit: "total", icon: "list.bullet")
            }
        }
    }

    private var exerciseLogsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Exercises")
                .font(.headline)

            ForEach(Array(exerciseLogs.enumerated()), id: \.element.id) { index, log in
                ExerciseLogDetailCard(exerciseLog: log, index: index + 1)
            }
        }
    }

    private func notesSection(_ notes: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes")
                .font(.headline)

            Text(notes)
                .font(.body)
                .foregroundColor(.secondary)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
        }
    }

    private var workoutIcon: String {
        switch workoutLog.workoutType {
        case .weightTraining: return "dumbbell.fill"
        case .running: return "figure.run"
        case .cycling: return "bicycle"
        case .yoga, .hotYoga: return "figure.mind.and.body"
        case .hiit: return "bolt.fill"
        case .cardio: return "heart.fill"
        case .flexibility: return "figure.flexibility"
        case .other: return "figure.mixed.cardio"
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.orange)

            Text(value)
                .font(.title2)
                .fontWeight(.bold)

            Text(unit)
                .font(.caption)
                .foregroundColor(.secondary)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
}

struct ExerciseLogDetailCard: View {
    let exerciseLog: ExerciseLog
    let index: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("\(index)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(Color.orange)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(exerciseLog.exerciseName)
                        .font(.headline)

                    Text(exerciseLog.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }

            // Sets
            VStack(spacing: 8) {
                HStack {
                    Text("Set")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                        .frame(width: 40, alignment: .center)

                    Text("Reps")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)

                    Text("Weight")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)

                    Text("Status")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                        .frame(width: 60, alignment: .center)
                }
                .padding(.horizontal, 8)

                Divider()

                ForEach(exerciseLog.sets, id: \.setNumber) { set in
                    SetLogRow(set: set)
                }
            }
            .padding(12)
            .background(Color.white)
            .cornerRadius(8)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
}

struct SetLogRow: View {
    let set: SetLog

    var body: some View {
        HStack {
            Text("\(set.setNumber)")
                .font(.subheadline)
                .frame(width: 40, alignment: .center)

            Text("\(set.reps)")
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .center)

            if let weight = set.weight {
                Text(String(format: "%.1f lbs", weight))
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .center)
            } else {
                Text("-")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
            }

            Image(systemName: set.completed ? "checkmark.circle.fill" : "circle")
                .foregroundColor(set.completed ? .green : .secondary)
                .frame(width: 60, alignment: .center)
        }
        .padding(.horizontal, 8)
    }
}

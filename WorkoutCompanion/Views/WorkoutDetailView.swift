import SwiftUI
import SwiftData

struct WorkoutDetailView: View {
    let workout: Workout
    @Environment(\.modelContext) private var modelContext
    @State private var showingStartWorkout = false

    private var exercises: [Exercise] {
        (workout.exercises ?? []).sorted { $0.orderIndex < $1.orderIndex }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 12) {
                    Text(workout.name)
                        .font(.title)
                        .fontWeight(.bold)

                    HStack {
                        Label(workout.workoutType.rawValue, systemImage: workoutIcon)
                            .font(.subheadline)
                            .foregroundColor(.orange)

                        Text("•")
                            .foregroundColor(.secondary)

                        Text(workout.focusArea.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Text("•")
                            .foregroundColor(.secondary)

                        Text("\(workout.duration) min")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    if let scheduledDate = workout.scheduledDate {
                        Text("Scheduled: \(scheduledDate, format: .dateTime.month().day().year())")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    if let notes = workout.notes {
                        Text(notes)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(12)

                // Exercises
                VStack(alignment: .leading, spacing: 12) {
                    Text("Exercises")
                        .font(.headline)
                        .padding(.horizontal)

                    ForEach(Array(exercises.enumerated()), id: \.element.id) { index, exercise in
                        ExerciseDetailCard(exercise: exercise, index: index + 1)
                    }
                }

                // Start button
                Button(action: { showingStartWorkout = true }) {
                    Label("Start Workout", systemImage: "play.fill")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.top)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showingStartWorkout) {
            ActiveWorkoutSessionView(workout: workout)
        }
    }

    private var workoutIcon: String {
        switch workout.workoutType {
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

struct ExerciseDetailCard: View {
    let exercise: Exercise
    let index: Int

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Index circle
            Text("\(index)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(Color.orange)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 8) {
                Text(exercise.name)
                    .font(.headline)

                HStack {
                    Label("\(exercise.targetSets) sets", systemImage: "repeat")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text("•")
                        .foregroundColor(.secondary)

                    Label("\(exercise.targetReps) reps", systemImage: "number")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if let weight = exercise.targetWeight {
                        Text("•")
                            .foregroundColor(.secondary)

                        Text("\(Int(weight)) lbs")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    if let duration = exercise.targetDuration {
                        Text("•")
                            .foregroundColor(.secondary)

                        Text("\(duration)s")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                if let restTime = exercise.restTime, restTime > 0 {
                    Label("Rest: \(restTime)s", systemImage: "timer")
                        .font(.caption)
                        .foregroundColor(.orange)
                }

                if let notes = exercise.notes {
                    Text(notes)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top, 2)
                }
            }

            Spacer()
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(10)
        .padding(.horizontal)
    }
}

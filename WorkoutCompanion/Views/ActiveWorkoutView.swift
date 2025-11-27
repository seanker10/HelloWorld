import SwiftUI
import SwiftData

struct ActiveWorkoutView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Workout.scheduledDate) private var workouts: [Workout]
    @State private var showingQuickStart = false

    private var todaysWorkouts: [Workout] {
        workouts.filter { workout in
            guard let scheduledDate = workout.scheduledDate else { return false }
            return Calendar.current.isDateInToday(scheduledDate)
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if todaysWorkouts.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "figure.strengthtraining.traditional")
                            .font(.system(size: 80))
                            .foregroundColor(.orange.opacity(0.5))

                        Text("No workouts scheduled for today")
                            .font(.headline)
                            .foregroundColor(.secondary)

                        Button(action: { showingQuickStart = true }) {
                            Label("Quick Start Workout", systemImage: "bolt.fill")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.orange)
                                .cornerRadius(12)
                        }
                    }
                    .padding()
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Today's Workouts")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)

                            ForEach(todaysWorkouts) { workout in
                                NavigationLink(destination: ActiveWorkoutSessionView(workout: workout)) {
                                    TodayWorkoutCard(workout: workout)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }

                            Button(action: { showingQuickStart = true }) {
                                HStack {
                                    Image(systemName: "bolt.fill")
                                    Text("Quick Start Different Workout")
                                }
                                .font(.headline)
                                .foregroundColor(.orange)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange.opacity(0.1))
                                .cornerRadius(12)
                            }
                            .padding(.horizontal)
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Workout")
            .sheet(isPresented: $showingQuickStart) {
                QuickStartWorkoutView()
            }
        }
    }
}

struct TodayWorkoutCard: View {
    let workout: Workout

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(workout.name)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)

                    HStack {
                        Label(workout.workoutType.rawValue, systemImage: workoutIcon)
                            .font(.subheadline)
                            .foregroundColor(.orange)

                        Text("•")
                            .foregroundColor(.secondary)

                        Text("\(workout.duration) min")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Text("•")
                            .foregroundColor(.secondary)

                        Text("\((workout.exercises ?? []).count) exercises")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                Image(systemName: "play.circle.fill")
                    .font(.system(size: 44))
                    .foregroundColor(.orange)
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color.orange.opacity(0.2), Color.red.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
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

struct QuickStartWorkoutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var templates: [WorkoutTemplate]

    var allTemplates: [WorkoutTemplate] {
        var all = templates
        all.append(contentsOf: WorkoutTemplate.presetTemplates)
        return all
    }

    var body: some View {
        NavigationView {
            List {
                ForEach(allTemplates) { template in
                    Button(action: {
                        startWorkout(from: template)
                    }) {
                        TemplateRow(template: template)
                    }
                }
            }
            .navigationTitle("Quick Start")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func startWorkout(from template: WorkoutTemplate) {
        // Create workout from template
        let workout = Workout(
            name: template.name,
            workoutType: template.workoutType,
            focusArea: template.focusArea,
            scheduledDate: Date(),
            duration: 60
        )

        for exerciseTemplate in template.exerciseTemplates {
            let exercise = Exercise(
                name: exerciseTemplate.name,
                category: exerciseTemplate.category,
                targetSets: exerciseTemplate.sets,
                targetReps: exerciseTemplate.reps,
                targetWeight: exerciseTemplate.weight,
                targetDuration: exerciseTemplate.duration,
                restTime: exerciseTemplate.restTime,
                orderIndex: exerciseTemplate.orderIndex
            )
            exercise.workout = workout
            modelContext.insert(exercise)
        }

        modelContext.insert(workout)
        try? modelContext.save()

        dismiss()
    }
}

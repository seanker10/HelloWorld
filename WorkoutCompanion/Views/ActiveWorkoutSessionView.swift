import SwiftUI
import SwiftData

struct ActiveWorkoutSessionView: View {
    let workout: Workout
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var healthKitManager: HealthKitManager

    @State private var currentExerciseIndex = 0
    @State private var exerciseLogs: [ExerciseLogData] = []
    @State private var startTime = Date()
    @State private var showingFinishAlert = false
    @State private var workoutNotes = ""

    private var exercises: [Exercise] {
        (workout.exercises ?? []).sorted { $0.orderIndex < $1.orderIndex }
    }

    private var currentExercise: Exercise? {
        exercises.indices.contains(currentExerciseIndex) ? exercises[currentExerciseIndex] : nil
    }

    private var progress: Double {
        exercises.isEmpty ? 0 : Double(currentExerciseIndex) / Double(exercises.count)
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                headerView

                // Progress bar
                ProgressView(value: progress)
                    .tint(.orange)
                    .padding(.horizontal)

                if let exercise = currentExercise {
                    ScrollView {
                        VStack(spacing: 24) {
                            // Exercise info
                            exerciseInfoCard(exercise: exercise)

                            // Sets logging
                            setsLoggingSection(exercise: exercise)

                            // Navigation buttons
                            navigationButtons
                        }
                        .padding()
                    }
                } else {
                    // Workout complete
                    workoutCompleteView
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        showingFinishAlert = true
                    }
                }
            }
            .alert("End Workout?", isPresented: $showingFinishAlert) {
                Button("Continue", role: .cancel) { }
                Button("End Without Saving", role: .destructive) {
                    dismiss()
                }
                Button("Save & End") {
                    saveWorkout()
                }
            } message: {
                Text("Do you want to save this workout?")
            }
            .onAppear {
                initializeExerciseLogs()
            }
        }
    }

    private var headerView: some View {
        VStack(spacing: 8) {
            Text(workout.name)
                .font(.title2)
                .fontWeight(.bold)

            HStack {
                Image(systemName: "timer")
                Text(elapsedTimeString)
                    .font(.subheadline)
                    .monospacedDigit()
            }
            .foregroundColor(.orange)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.orange.opacity(0.1))
    }

    private func exerciseInfoCard(exercise: Exercise) -> some View {
        VStack(spacing: 16) {
            Text(exercise.name)
                .font(.title)
                .fontWeight(.bold)

            HStack(spacing: 24) {
                VStack {
                    Text("\(exercise.targetSets)")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("Sets")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                VStack {
                    Text("\(exercise.targetReps)")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("Reps")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                if let weight = exercise.targetWeight {
                    VStack {
                        Text("\(Int(weight))")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("lbs")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                if let rest = exercise.restTime {
                    VStack {
                        Text("\(rest)")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("Rest (s)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }

    private func setsLoggingSection(exercise: Exercise) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Log Sets")
                .font(.headline)

            ForEach(0..<exercise.targetSets, id: \.self) { setIndex in
                SetLoggingRow(
                    setNumber: setIndex + 1,
                    targetReps: exercise.targetReps,
                    targetWeight: exercise.targetWeight,
                    setLog: binding(for: currentExerciseIndex, setIndex: setIndex)
                )
            }
        }
    }

    private var navigationButtons: some View {
        HStack(spacing: 16) {
            if currentExerciseIndex > 0 {
                Button(action: previousExercise) {
                    Label("Previous", systemImage: "chevron.left")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(.primary)
                        .cornerRadius(12)
                }
            }

            Button(action: nextExercise) {
                Label(currentExerciseIndex < exercises.count - 1 ? "Next" : "Finish", systemImage: "chevron.right")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
        }
    }

    private var workoutCompleteView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 100))
                .foregroundColor(.green)

            Text("Workout Complete!")
                .font(.title)
                .fontWeight(.bold)

            VStack(spacing: 12) {
                HStack {
                    Text("Duration:")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(elapsedTimeString)
                        .fontWeight(.semibold)
                }

                HStack {
                    Text("Exercises:")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(exercises.count)")
                        .fontWeight(.semibold)
                }

                HStack {
                    Text("Total Sets:")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(totalCompletedSets)")
                        .fontWeight(.semibold)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(12)

            VStack(alignment: .leading, spacing: 8) {
                Text("Notes")
                    .font(.headline)
                TextEditor(text: $workoutNotes)
                    .frame(height: 100)
                    .padding(8)
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(8)
            }

            Button(action: saveWorkout) {
                Text("Save Workout")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .cornerRadius(12)
            }

            Spacer()
        }
        .padding()
    }

    private var elapsedTimeString: String {
        let elapsed = Int(Date().timeIntervalSince(startTime))
        let minutes = elapsed / 60
        let seconds = elapsed % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private var totalCompletedSets: Int {
        exerciseLogs.reduce(0) { total, log in
            total + log.sets.filter { $0.completed }.count
        }
    }

    private func initializeExerciseLogs() {
        exerciseLogs = exercises.map { exercise in
            ExerciseLogData(
                exerciseName: exercise.name,
                category: exercise.category,
                sets: (0..<exercise.targetSets).map { setNum in
                    SetLog(setNumber: setNum + 1, reps: exercise.targetReps, weight: exercise.targetWeight)
                }
            )
        }
    }

    private func binding(for exerciseIndex: Int, setIndex: Int) -> Binding<SetLog> {
        Binding(
            get: {
                exerciseLogs[exerciseIndex].sets[setIndex]
            },
            set: { newValue in
                exerciseLogs[exerciseIndex].sets[setIndex] = newValue
            }
        )
    }

    private func previousExercise() {
        if currentExerciseIndex > 0 {
            currentExerciseIndex -= 1
        }
    }

    private func nextExercise() {
        if currentExerciseIndex < exercises.count - 1 {
            currentExerciseIndex += 1
        } else {
            currentExerciseIndex = exercises.count // Move to completion view
        }
    }

    private func saveWorkout() {
        let duration = Int(Date().timeIntervalSince(startTime) / 60)

        let workoutLog = WorkoutLog(
            workoutName: workout.name,
            workoutType: workout.workoutType,
            focusArea: workout.focusArea,
            date: startTime,
            duration: duration,
            notes: workoutNotes.isEmpty ? nil : workoutNotes
        )

        for (index, logData) in exerciseLogs.enumerated() {
            let exerciseLog = ExerciseLog(
                exerciseName: logData.exerciseName,
                category: logData.category,
                sets: logData.sets,
                orderIndex: index
            )
            exerciseLog.workoutLog = workoutLog
            modelContext.insert(exerciseLog)
        }

        modelContext.insert(workoutLog)
        try? modelContext.save()

        // Save to HealthKit
        Task {
            try? await healthKitManager.saveWorkoutToHealthKit(workoutLog: workoutLog)
        }

        dismiss()
    }
}

struct ExerciseLogData {
    let exerciseName: String
    let category: ExerciseCategory
    var sets: [SetLog]
}

struct SetLoggingRow: View {
    let setNumber: Int
    let targetReps: Int
    let targetWeight: Double?
    @Binding var setLog: SetLog

    var body: some View {
        HStack(spacing: 16) {
            // Set number
            Text("\(setNumber)")
                .font(.headline)
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(setLog.completed ? Color.green : Color.gray)
                .clipShape(Circle())

            // Reps input
            HStack {
                Text("Reps:")
                    .foregroundColor(.secondary)
                Stepper("\(setLog.reps)", value: $setLog.reps, in: 0...100)
                    .labelsHidden()
                TextField("", value: $setLog.reps, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .frame(width: 50)
                    .padding(8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
            }

            // Weight input
            if targetWeight != nil {
                HStack {
                    Text("lbs:")
                        .foregroundColor(.secondary)
                    TextField("", value: $setLog.weight, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.center)
                        .frame(width: 60)
                        .padding(8)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
            }

            // Complete button
            Button(action: { setLog.completed.toggle() }) {
                Image(systemName: setLog.completed ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(setLog.completed ? .green : .gray)
            }
        }
        .padding()
        .background(setLog.completed ? Color.green.opacity(0.1) : Color.gray.opacity(0.05))
        .cornerRadius(10)
    }
}

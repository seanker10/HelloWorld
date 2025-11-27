import SwiftUI
import SwiftData

struct WorkoutBuilderView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var templates: [WorkoutTemplate]

    @State private var selectedDate: Date
    @State private var workoutName = ""
    @State private var selectedType: WorkoutType = .weightTraining
    @State private var selectedFocus: FocusArea = .fullBody
    @State private var duration = 60
    @State private var exercises: [ExerciseBuilder] = []
    @State private var notes = ""

    @State private var showingTemplates = false
    @State private var showingExercisePicker = false

    init(selectedDate: Date = Date()) {
        _selectedDate = State(initialValue: selectedDate)
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Workout Details")) {
                    TextField("Workout Name", text: $workoutName)

                    DatePicker("Scheduled Date", selection: $selectedDate, displayedComponents: .date)

                    Picker("Type", selection: $selectedType) {
                        ForEach(WorkoutType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }

                    Picker("Focus Area", selection: $selectedFocus) {
                        ForEach(FocusArea.allCases, id: \.self) { focus in
                            Text(focus.rawValue).tag(focus)
                        }
                    }

                    Stepper("Duration: \(duration) min", value: $duration, in: 15...180, step: 15)
                }

                Section(header: Text("Template")) {
                    Button("Use Template") {
                        showingTemplates = true
                    }
                }

                Section(header: HStack {
                    Text("Exercises")
                    Spacer()
                    Button("Add Exercise") {
                        showingExercisePicker = true
                    }
                    .font(.caption)
                    .foregroundColor(.orange)
                }) {
                    if exercises.isEmpty {
                        Text("No exercises added")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    } else {
                        ForEach(exercises.indices, id: \.self) { index in
                            NavigationLink(destination: ExerciseBuilderDetailView(exercise: $exercises[index])) {
                                ExerciseBuilderRow(exercise: exercises[index])
                            }
                        }
                        .onDelete(perform: deleteExercises)
                        .onMove(perform: moveExercises)
                    }
                }

                Section(header: Text("Notes")) {
                    TextEditor(text: $notes)
                        .frame(height: 80)
                }
            }
            .navigationTitle("Build Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveWorkout()
                    }
                    .disabled(workoutName.isEmpty)
                }
            }
            .sheet(isPresented: $showingTemplates) {
                TemplatePickerView(templates: getAllTemplates()) { template in
                    applyTemplate(template)
                    showingTemplates = false
                }
            }
            .sheet(isPresented: $showingExercisePicker) {
                ExercisePickerView { exerciseName, category in
                    addExercise(name: exerciseName, category: category)
                    showingExercisePicker = false
                }
            }
        }
    }

    private func getAllTemplates() -> [WorkoutTemplate] {
        var allTemplates = templates
        allTemplates.append(contentsOf: WorkoutTemplate.presetTemplates)
        return allTemplates
    }

    private func applyTemplate(_ template: WorkoutTemplate) {
        workoutName = template.name
        selectedType = template.workoutType
        selectedFocus = template.focusArea
        exercises = template.exerciseTemplates.map { ExerciseBuilder(from: $0) }
    }

    private func addExercise(name: String, category: ExerciseCategory) {
        let builder = ExerciseBuilder(
            name: name,
            category: category,
            orderIndex: exercises.count
        )
        exercises.append(builder)
    }

    private func deleteExercises(at offsets: IndexSet) {
        exercises.remove(atOffsets: offsets)
        reorderExercises()
    }

    private func moveExercises(from source: IndexSet, to destination: Int) {
        exercises.move(fromOffsets: source, toOffset: destination)
        reorderExercises()
    }

    private func reorderExercises() {
        for (index, _) in exercises.enumerated() {
            exercises[index].orderIndex = index
        }
    }

    private func saveWorkout() {
        let workout = Workout(
            name: workoutName,
            workoutType: selectedType,
            focusArea: selectedFocus,
            scheduledDate: selectedDate,
            duration: duration,
            notes: notes.isEmpty ? nil : notes
        )

        for exerciseBuilder in exercises {
            let exercise = Exercise(
                name: exerciseBuilder.name,
                category: exerciseBuilder.category,
                targetSets: exerciseBuilder.targetSets,
                targetReps: exerciseBuilder.targetReps,
                targetWeight: exerciseBuilder.targetWeight,
                targetDuration: exerciseBuilder.targetDuration,
                restTime: exerciseBuilder.restTime,
                notes: exerciseBuilder.notes,
                orderIndex: exerciseBuilder.orderIndex
            )
            exercise.workout = workout
            modelContext.insert(exercise)
        }

        modelContext.insert(workout)
        try? modelContext.save()
        dismiss()
    }
}

struct ExerciseBuilder: Identifiable {
    let id = UUID()
    var name: String
    var category: ExerciseCategory
    var targetSets: Int = 3
    var targetReps: Int = 10
    var targetWeight: Double?
    var targetDuration: Int?
    var restTime: Int = 60
    var notes: String?
    var orderIndex: Int

    init(name: String, category: ExerciseCategory, orderIndex: Int = 0) {
        self.name = name
        self.category = category
        self.orderIndex = orderIndex
    }

    init(from template: ExerciseTemplate) {
        self.name = template.name
        self.category = template.category
        self.targetSets = template.sets
        self.targetReps = template.reps
        self.targetWeight = template.weight
        self.targetDuration = template.duration
        self.restTime = template.restTime
        self.orderIndex = template.orderIndex
    }
}

struct ExerciseBuilderRow: View {
    let exercise: ExerciseBuilder

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(exercise.name)
                .font(.headline)

            HStack {
                Text("\(exercise.targetSets) sets × \(exercise.targetReps) reps")
                    .font(.caption)
                    .foregroundColor(.secondary)

                if let weight = exercise.targetWeight {
                    Text("• \(Int(weight)) lbs")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

struct ExerciseBuilderDetailView: View {
    @Binding var exercise: ExerciseBuilder
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section(header: Text("Exercise Info")) {
                Text(exercise.name)
                    .font(.headline)

                Picker("Category", selection: $exercise.category) {
                    ForEach(ExerciseCategory.allCases, id: \.self) { category in
                        Text(category.rawValue).tag(category)
                    }
                }
            }

            Section(header: Text("Targets")) {
                Stepper("Sets: \(exercise.targetSets)", value: $exercise.targetSets, in: 1...10)
                Stepper("Reps: \(exercise.targetReps)", value: $exercise.targetReps, in: 1...50)

                HStack {
                    Text("Weight (lbs)")
                    Spacer()
                    TextField("Optional", value: $exercise.targetWeight, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }

                HStack {
                    Text("Duration (seconds)")
                    Spacer()
                    TextField("Optional", value: $exercise.targetDuration, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                }

                Stepper("Rest: \(exercise.restTime)s", value: $exercise.restTime, in: 0...300, step: 15)
            }

            Section(header: Text("Notes")) {
                TextEditor(text: Binding(
                    get: { exercise.notes ?? "" },
                    set: { exercise.notes = $0.isEmpty ? nil : $0 }
                ))
                .frame(height: 80)
            }
        }
        .navigationTitle("Edit Exercise")
        .navigationBarTitleDisplayMode(.inline)
    }
}

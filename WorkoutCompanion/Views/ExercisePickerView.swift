import SwiftUI
import SwiftData

struct ExercisePickerView: View {
    let onSelect: (String, ExerciseCategory) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var workoutLogs: [WorkoutLog]

    @State private var searchText = ""
    @State private var selectedCategory: ExerciseCategory?
    @State private var showingCustomExercise = false
    @State private var customExerciseName = ""

    private var filteredExercises: [String] {
        let exercises = ExerciseDatabase.searchExercises(query: searchText)

        if let category = selectedCategory {
            return exercises.filter { ExerciseDatabase.getCategory(for: $0) == category }
        }

        return exercises
    }

    private var recommendedExercises: [String] {
        // Get exercises from recent workout logs
        let recentLogs = workoutLogs
            .sorted { $0.date > $1.date }
            .prefix(10)

        var exerciseCount: [String: Int] = [:]
        for log in recentLogs {
            if let exercises = log.exerciseLogs {
                for exercise in exercises {
                    exerciseCount[exercise.exerciseName, default: 0] += 1
                }
            }
        }

        return exerciseCount
            .sorted { $0.value > $1.value }
            .prefix(5)
            .map { $0.key }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                SearchBar(text: $searchText)
                    .padding()

                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        CategoryFilterButton(
                            title: "All",
                            isSelected: selectedCategory == nil,
                            action: { selectedCategory = nil }
                        )

                        ForEach(ExerciseCategory.allCases, id: \.self) { category in
                            CategoryFilterButton(
                                title: category.rawValue,
                                isSelected: selectedCategory == category,
                                action: { selectedCategory = category }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom)

                // Exercise list
                List {
                    if !recommendedExercises.isEmpty && searchText.isEmpty && selectedCategory == nil {
                        Section(header: Text("Recommended")) {
                            ForEach(recommendedExercises, id: \.self) { exercise in
                                ExercisePickerRow(
                                    name: exercise,
                                    category: ExerciseDatabase.getCategory(for: exercise),
                                    isRecommended: true
                                ) {
                                    onSelect(exercise, ExerciseDatabase.getCategory(for: exercise))
                                }
                            }
                        }
                    }

                    Section(header: Text("Exercises")) {
                        ForEach(filteredExercises, id: \.self) { exercise in
                            ExercisePickerRow(
                                name: exercise,
                                category: ExerciseDatabase.getCategory(for: exercise),
                                isRecommended: false
                            ) {
                                onSelect(exercise, ExerciseDatabase.getCategory(for: exercise))
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Add Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Custom") {
                        showingCustomExercise = true
                    }
                }
            }
            .alert("Add Custom Exercise", isPresented: $showingCustomExercise) {
                TextField("Exercise Name", text: $customExerciseName)
                Button("Cancel", role: .cancel) {
                    customExerciseName = ""
                }
                Button("Add") {
                    if !customExerciseName.isEmpty {
                        onSelect(customExerciseName, .fullBody)
                        customExerciseName = ""
                    }
                }
            }
        }
    }
}

struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.orange : Color.gray.opacity(0.2))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}

struct ExercisePickerRow: View {
    let name: String
    let category: ExerciseCategory
    let isRecommended: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(name)
                            .font(.headline)
                            .foregroundColor(.primary)

                        if isRecommended {
                            Image(systemName: "star.fill")
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                    }

                    Text(category.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.orange)
            }
        }
    }
}

struct SearchBar: View {
    @Binding var text: String

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)

            TextField("Search exercises", text: $text)

            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(8)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
}

import Foundation
import SwiftData

enum ExerciseCategory: String, Codable, CaseIterable {
    case chest = "Chest"
    case back = "Back"
    case shoulders = "Shoulders"
    case arms = "Arms"
    case legs = "Legs"
    case core = "Core"
    case cardio = "Cardio"
    case flexibility = "Flexibility"
    case fullBody = "Full Body"
}

@Model
final class Exercise {
    @Attribute(.unique) var id: UUID
    var name: String
    var category: ExerciseCategory
    var targetSets: Int
    var targetReps: Int
    var targetWeight: Double? // in lbs or kg
    var targetDuration: Int? // for cardio exercises, in seconds
    var restTime: Int? // in seconds
    var notes: String?
    var orderIndex: Int

    @Relationship(deleteRule: .nullify, inverse: \Workout.exercises) var workout: Workout?

    init(id: UUID = UUID(),
         name: String,
         category: ExerciseCategory,
         targetSets: Int = 3,
         targetReps: Int = 10,
         targetWeight: Double? = nil,
         targetDuration: Int? = nil,
         restTime: Int? = 60,
         notes: String? = nil,
         orderIndex: Int = 0) {
        self.id = id
        self.name = name
        self.category = category
        self.targetSets = targetSets
        self.targetReps = targetReps
        self.targetWeight = targetWeight
        self.targetDuration = targetDuration
        self.restTime = restTime
        self.notes = notes
        self.orderIndex = orderIndex
    }
}

// Pre-defined exercises database
struct ExerciseDatabase {
    static let exercises: [String: ExerciseCategory] = [
        // Chest
        "Bench Press": .chest,
        "Incline Bench Press": .chest,
        "Dumbbell Fly": .chest,
        "Push-ups": .chest,
        "Cable Crossover": .chest,

        // Back
        "Deadlift": .back,
        "Pull-ups": .back,
        "Barbell Row": .back,
        "Lat Pulldown": .back,
        "Seated Cable Row": .back,
        "T-Bar Row": .back,

        // Shoulders
        "Overhead Press": .shoulders,
        "Lateral Raise": .shoulders,
        "Front Raise": .shoulders,
        "Rear Delt Fly": .shoulders,
        "Arnold Press": .shoulders,

        // Arms
        "Bicep Curl": .arms,
        "Hammer Curl": .arms,
        "Tricep Dip": .arms,
        "Tricep Extension": .arms,
        "Skull Crusher": .arms,

        // Legs
        "Squat": .legs,
        "Leg Press": .legs,
        "Lunges": .legs,
        "Leg Curl": .legs,
        "Leg Extension": .legs,
        "Calf Raise": .legs,
        "Romanian Deadlift": .legs,

        // Core
        "Plank": .core,
        "Crunches": .core,
        "Russian Twist": .core,
        "Leg Raises": .core,
        "Mountain Climbers": .core,

        // Cardio
        "Treadmill": .cardio,
        "Stair Climber": .cardio,
        "Rowing Machine": .cardio,
        "Elliptical": .cardio,
        "Cycling": .cardio,
        "Jump Rope": .cardio
    ]

    static func searchExercises(query: String) -> [String] {
        if query.isEmpty {
            return Array(exercises.keys).sorted()
        }
        return exercises.keys.filter { $0.localizedCaseInsensitiveContains(query) }.sorted()
    }

    static func getCategory(for exerciseName: String) -> ExerciseCategory {
        return exercises[exerciseName] ?? .fullBody
    }
}

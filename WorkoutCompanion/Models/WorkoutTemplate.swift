import Foundation
import SwiftData

@Model
final class WorkoutTemplate {
    @Attribute(.unique) var id: UUID
    var name: String
    var workoutType: WorkoutType
    var focusArea: FocusArea
    var templateDescription: String?
    var isPreset: Bool // true for system templates, false for user-created
    var exerciseTemplates: [ExerciseTemplate]
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \User.templates) var user: User?

    init(id: UUID = UUID(),
         name: String,
         workoutType: WorkoutType,
         focusArea: FocusArea,
         description: String? = nil,
         isPreset: Bool = false,
         exerciseTemplates: [ExerciseTemplate] = []) {
        self.id = id
        self.name = name
        self.workoutType = workoutType
        self.focusArea = focusArea
        self.templateDescription = description
        self.isPreset = isPreset
        self.exerciseTemplates = exerciseTemplates
        self.createdAt = Date()
    }
}

struct ExerciseTemplate: Codable {
    var name: String
    var category: ExerciseCategory
    var sets: Int
    var reps: Int
    var weight: Double?
    var duration: Int?
    var restTime: Int
    var orderIndex: Int

    init(name: String,
         category: ExerciseCategory,
         sets: Int = 3,
         reps: Int = 10,
         weight: Double? = nil,
         duration: Int? = nil,
         restTime: Int = 60,
         orderIndex: Int = 0) {
        self.name = name
        self.category = category
        self.sets = sets
        self.reps = reps
        self.weight = weight
        self.duration = duration
        self.restTime = restTime
        self.orderIndex = orderIndex
    }
}

// Preset templates
extension WorkoutTemplate {
    static let presetTemplates: [WorkoutTemplate] = [
        WorkoutTemplate(
            name: "Lower Body Circuit",
            workoutType: .weightTraining,
            focusArea: .lowerBody,
            description: "Complete lower body workout with compound movements",
            isPreset: true,
            exerciseTemplates: [
                ExerciseTemplate(name: "Squat", category: .legs, sets: 4, reps: 8, restTime: 90, orderIndex: 0),
                ExerciseTemplate(name: "Deadlift", category: .back, sets: 4, reps: 6, restTime: 120, orderIndex: 1),
                ExerciseTemplate(name: "Leg Press", category: .legs, sets: 3, reps: 12, restTime: 60, orderIndex: 2),
                ExerciseTemplate(name: "Leg Curl", category: .legs, sets: 3, reps: 12, restTime: 60, orderIndex: 3),
                ExerciseTemplate(name: "Calf Raise", category: .legs, sets: 3, reps: 15, restTime: 45, orderIndex: 4),
                ExerciseTemplate(name: "Stair Climber", category: .cardio, sets: 1, reps: 1, duration: 600, restTime: 0, orderIndex: 5)
            ]
        ),
        WorkoutTemplate(
            name: "Upper Body Push",
            workoutType: .weightTraining,
            focusArea: .upperBody,
            description: "Push-focused upper body workout",
            isPreset: true,
            exerciseTemplates: [
                ExerciseTemplate(name: "Bench Press", category: .chest, sets: 4, reps: 8, restTime: 90, orderIndex: 0),
                ExerciseTemplate(name: "Overhead Press", category: .shoulders, sets: 4, reps: 8, restTime: 90, orderIndex: 1),
                ExerciseTemplate(name: "Incline Bench Press", category: .chest, sets: 3, reps: 10, restTime: 60, orderIndex: 2),
                ExerciseTemplate(name: "Lateral Raise", category: .shoulders, sets: 3, reps: 12, restTime: 45, orderIndex: 3),
                ExerciseTemplate(name: "Tricep Dip", category: .arms, sets: 3, reps: 10, restTime: 60, orderIndex: 4)
            ]
        ),
        WorkoutTemplate(
            name: "Upper Body Pull",
            workoutType: .weightTraining,
            focusArea: .upperBody,
            description: "Pull-focused upper body workout",
            isPreset: true,
            exerciseTemplates: [
                ExerciseTemplate(name: "Pull-ups", category: .back, sets: 4, reps: 8, restTime: 90, orderIndex: 0),
                ExerciseTemplate(name: "Barbell Row", category: .back, sets: 4, reps: 8, restTime: 90, orderIndex: 1),
                ExerciseTemplate(name: "Lat Pulldown", category: .back, sets: 3, reps: 10, restTime: 60, orderIndex: 2),
                ExerciseTemplate(name: "Bicep Curl", category: .arms, sets: 3, reps: 12, restTime: 45, orderIndex: 3),
                ExerciseTemplate(name: "Hammer Curl", category: .arms, sets: 3, reps: 12, restTime: 45, orderIndex: 4)
            ]
        ),
        WorkoutTemplate(
            name: "Full Body HIIT",
            workoutType: .hiit,
            focusArea: .fullBody,
            description: "High-intensity full body circuit",
            isPreset: true,
            exerciseTemplates: [
                ExerciseTemplate(name: "Burpees", category: .fullBody, sets: 3, reps: 15, restTime: 30, orderIndex: 0),
                ExerciseTemplate(name: "Mountain Climbers", category: .core, sets: 3, reps: 20, restTime: 30, orderIndex: 1),
                ExerciseTemplate(name: "Jump Rope", category: .cardio, sets: 3, reps: 1, duration: 60, restTime: 30, orderIndex: 2),
                ExerciseTemplate(name: "Push-ups", category: .chest, sets: 3, reps: 15, restTime: 30, orderIndex: 3),
                ExerciseTemplate(name: "Squat", category: .legs, sets: 3, reps: 20, restTime: 30, orderIndex: 4)
            ]
        ),
        WorkoutTemplate(
            name: "Core Crusher",
            workoutType: .weightTraining,
            focusArea: .core,
            description: "Comprehensive core workout",
            isPreset: true,
            exerciseTemplates: [
                ExerciseTemplate(name: "Plank", category: .core, sets: 3, reps: 1, duration: 60, restTime: 30, orderIndex: 0),
                ExerciseTemplate(name: "Russian Twist", category: .core, sets: 3, reps: 20, restTime: 30, orderIndex: 1),
                ExerciseTemplate(name: "Leg Raises", category: .core, sets: 3, reps: 15, restTime: 30, orderIndex: 2),
                ExerciseTemplate(name: "Crunches", category: .core, sets: 3, reps: 20, restTime: 30, orderIndex: 3),
                ExerciseTemplate(name: "Mountain Climbers", category: .core, sets: 3, reps: 20, restTime: 30, orderIndex: 4)
            ]
        )
    ]
}

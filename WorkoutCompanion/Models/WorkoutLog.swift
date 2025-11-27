import Foundation
import SwiftData

@Model
final class WorkoutLog {
    @Attribute(.unique) var id: UUID
    var workoutName: String
    var workoutType: WorkoutType
    var focusArea: FocusArea
    var date: Date
    var duration: Int // actual duration in minutes
    var notes: String?
    var caloriesBurned: Int?
    var heartRateAverage: Int?
    var isFromAppleWatch: Bool
    var appleWorkoutUUID: String? // For syncing with Apple Health

    @Relationship(deleteRule: .cascade) var exerciseLogs: [ExerciseLog]?
    @Relationship(deleteRule: .nullify, inverse: \User.workoutLogs) var user: User?

    init(id: UUID = UUID(),
         workoutName: String,
         workoutType: WorkoutType,
         focusArea: FocusArea,
         date: Date = Date(),
         duration: Int,
         notes: String? = nil,
         caloriesBurned: Int? = nil,
         heartRateAverage: Int? = nil,
         isFromAppleWatch: Bool = false,
         appleWorkoutUUID: String? = nil) {
        self.id = id
        self.workoutName = workoutName
        self.workoutType = workoutType
        self.focusArea = focusArea
        self.date = date
        self.duration = duration
        self.notes = notes
        self.caloriesBurned = caloriesBurned
        self.heartRateAverage = heartRateAverage
        self.isFromAppleWatch = isFromAppleWatch
        self.appleWorkoutUUID = appleWorkoutUUID
    }
}

@Model
final class ExerciseLog {
    @Attribute(.unique) var id: UUID
    var exerciseName: String
    var category: ExerciseCategory
    var sets: [SetLog]
    var notes: String?
    var orderIndex: Int

    @Relationship(deleteRule: .nullify, inverse: \WorkoutLog.exerciseLogs) var workoutLog: WorkoutLog?

    init(id: UUID = UUID(),
         exerciseName: String,
         category: ExerciseCategory,
         sets: [SetLog] = [],
         notes: String? = nil,
         orderIndex: Int = 0) {
        self.id = id
        self.exerciseName = exerciseName
        self.category = category
        self.sets = sets
        self.notes = notes
        self.orderIndex = orderIndex
    }
}

struct SetLog: Codable {
    var setNumber: Int
    var reps: Int
    var weight: Double?
    var duration: Int? // for cardio/timed exercises
    var completed: Bool

    init(setNumber: Int, reps: Int = 0, weight: Double? = nil, duration: Int? = nil, completed: Bool = false) {
        self.setNumber = setNumber
        self.reps = reps
        self.weight = weight
        self.duration = duration
        self.completed = completed
    }
}

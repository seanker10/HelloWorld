import Foundation
import SwiftData

enum WorkoutType: String, Codable, CaseIterable {
    case weightTraining = "Weight Training"
    case running = "Running"
    case cycling = "Cycling"
    case yoga = "Yoga"
    case hotYoga = "Hot Yoga"
    case hiit = "HIIT"
    case cardio = "Cardio"
    case flexibility = "Flexibility"
    case other = "Other"
}

enum FocusArea: String, Codable, CaseIterable {
    case upperBody = "Upper Body"
    case lowerBody = "Lower Body"
    case fullBody = "Full Body"
    case core = "Core"
    case cardio = "Cardio"
    case flexibility = "Flexibility"
    case endurance = "Endurance"
    case strength = "Strength"
}

@Model
final class Workout {
    @Attribute(.unique) var id: UUID
    var name: String
    var workoutType: WorkoutType
    var focusArea: FocusArea
    var scheduledDate: Date?
    var duration: Int // in minutes
    var notes: String?
    var createdAt: Date

    @Relationship(deleteRule: .cascade) var exercises: [Exercise]?
    @Relationship(deleteRule: .nullify, inverse: \User.workouts) var user: User?

    init(id: UUID = UUID(),
         name: String,
         workoutType: WorkoutType,
         focusArea: FocusArea,
         scheduledDate: Date? = nil,
         duration: Int = 60,
         notes: String? = nil) {
        self.id = id
        self.name = name
        self.workoutType = workoutType
        self.focusArea = focusArea
        self.scheduledDate = scheduledDate
        self.duration = duration
        self.notes = notes
        self.createdAt = Date()
    }
}

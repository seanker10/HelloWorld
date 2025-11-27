import Foundation
import SwiftData

@Model
final class User {
    @Attribute(.unique) var id: UUID
    var email: String
    var name: String
    var createdAt: Date
    var appleUserID: String?

    @Relationship(deleteRule: .cascade) var workouts: [Workout]?
    @Relationship(deleteRule: .cascade) var workoutLogs: [WorkoutLog]?
    @Relationship(deleteRule: .cascade) var templates: [WorkoutTemplate]?

    init(id: UUID = UUID(), email: String, name: String, appleUserID: String? = nil) {
        self.id = id
        self.email = email
        self.name = name
        self.appleUserID = appleUserID
        self.createdAt = Date()
    }
}

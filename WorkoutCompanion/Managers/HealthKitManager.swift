import Foundation
import HealthKit
import SwiftData

class HealthKitManager: ObservableObject {
    let healthStore = HKHealthStore()
    @Published var isAuthorized = false

    // HealthKit data types we want to read and write
    let typesToRead: Set<HKObjectType> = [
        HKObjectType.workoutType(),
        HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKObjectType.quantityType(forIdentifier: .heartRate)!,
        HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
        HKObjectType.quantityType(forIdentifier: .distanceCycling)!
    ]

    let typesToWrite: Set<HKSampleType> = [
        HKObjectType.workoutType(),
        HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!
    ]

    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("Health data not available")
            return
        }

        do {
            try await healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead)
            await MainActor.run {
                isAuthorized = true
            }
        } catch {
            print("Failed to request HealthKit authorization: \(error)")
        }
    }

    // Fetch workouts from Apple Watch/Health
    func fetchRecentWorkouts(completion: @escaping ([HKWorkout]) -> Void) {
        let workoutType = HKObjectType.workoutType()
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let query = HKSampleQuery(sampleType: workoutType, predicate: nil, limit: 100, sortDescriptors: [sortDescriptor]) { query, samples, error in
            guard let workouts = samples as? [HKWorkout], error == nil else {
                completion([])
                return
            }
            completion(workouts)
        }
        healthStore.execute(query)
    }

    // Convert HK Workout to our WorkoutLog
    func convertHKWorkoutToLog(_ hkWorkout: HKWorkout) -> WorkoutLog {
        let workoutType = mapHKWorkoutType(hkWorkout.workoutActivityType)
        let focusArea = determineFocusArea(from: hkWorkout.workoutActivityType)
        let duration = Int(hkWorkout.duration / 60) // Convert to minutes

        let calories = hkWorkout.totalEnergyBurned?.doubleValue(for: .kilocalorie())
        let heartRate = fetchAverageHeartRate(for: hkWorkout)

        return WorkoutLog(
            workoutName: hkWorkout.workoutActivityType.name,
            workoutType: workoutType,
            focusArea: focusArea,
            date: hkWorkout.startDate,
            duration: duration,
            caloriesBurned: calories.map { Int($0) },
            heartRateAverage: heartRate,
            isFromAppleWatch: true,
            appleWorkoutUUID: hkWorkout.uuid.uuidString
        )
    }

    // Save workout to HealthKit
    func saveWorkoutToHealthKit(workoutLog: WorkoutLog) async throws {
        let activityType = mapToHKWorkoutActivityType(workoutLog.workoutType)
        let startDate = workoutLog.date
        let endDate = startDate.addingTimeInterval(TimeInterval(workoutLog.duration * 60))

        var energyBurned: HKQuantity?
        if let calories = workoutLog.caloriesBurned {
            energyBurned = HKQuantity(unit: .kilocalorie(), doubleValue: Double(calories))
        }

        let workout = HKWorkout(
            activityType: activityType,
            start: startDate,
            end: endDate,
            duration: TimeInterval(workoutLog.duration * 60),
            totalEnergyBurned: energyBurned,
            totalDistance: nil,
            metadata: [HKMetadataKeyIndoorWorkout: true]
        )

        try await healthStore.save(workout)
    }

    private func fetchAverageHeartRate(for workout: HKWorkout) -> Int? {
        // This would require a more complex query in a real app
        return nil
    }

    private func mapHKWorkoutType(_ type: HKWorkoutActivityType) -> WorkoutType {
        switch type {
        case .traditionalStrengthTraining, .functionalStrengthTraining:
            return .weightTraining
        case .running:
            return .running
        case .cycling:
            return .cycling
        case .yoga:
            return .yoga
        case .highIntensityIntervalTraining:
            return .hiit
        default:
            return .other
        }
    }

    private func mapToHKWorkoutActivityType(_ type: WorkoutType) -> HKWorkoutActivityType {
        switch type {
        case .weightTraining:
            return .traditionalStrengthTraining
        case .running:
            return .running
        case .cycling:
            return .cycling
        case .yoga, .hotYoga:
            return .yoga
        case .hiit:
            return .highIntensityIntervalTraining
        case .cardio:
            return .cardio
        default:
            return .other
        }
    }

    private func determineFocusArea(from type: HKWorkoutActivityType) -> FocusArea {
        switch type {
        case .running, .cycling, .elliptical:
            return .cardio
        case .yoga, .flexibility:
            return .flexibility
        case .traditionalStrengthTraining, .functionalStrengthTraining:
            return .strength
        default:
            return .fullBody
        }
    }
}

extension HKWorkoutActivityType {
    var name: String {
        switch self {
        case .running: return "Running"
        case .cycling: return "Cycling"
        case .yoga: return "Yoga"
        case .traditionalStrengthTraining: return "Strength Training"
        case .functionalStrengthTraining: return "Functional Training"
        case .highIntensityIntervalTraining: return "HIIT"
        case .elliptical: return "Elliptical"
        case .rowing: return "Rowing"
        case .swimming: return "Swimming"
        default: return "Workout"
        }
    }
}

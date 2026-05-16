import Foundation
import HealthKit

@MainActor
@Observable
final class HealthKitService {
    static let shared = HealthKitService()

    private let healthStore = HKHealthStore()
    var isAuthorized = false

    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else { return }

        let typesToWrite: Set<HKSampleType> = [
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.stepCount),
            HKWorkoutType.workoutType(),
        ]

        let typesToRead: Set<HKObjectType> = [
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.stepCount),
        ]

        do {
            try await healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead)
            isAuthorized = true
        } catch {
            print("HealthKit authorization failed: \(error)")
        }
    }

    func logWorkout(name: String, calories: Double = 5.0) async {
        guard isAuthorized else { return }

        let workout = HKWorkout(
            activityType: .functionalStrengthTraining,
            start: Date().addingTimeInterval(-60),
            end: Date()
        )

        do {
            try await healthStore.save(workout)

            let energyType = HKQuantityType(.activeEnergyBurned)
            let energySample = HKQuantitySample(
                type: energyType,
                quantity: HKQuantity(unit: .kilocalorie(), doubleValue: calories),
                start: Date().addingTimeInterval(-60),
                end: Date()
            )
            try await healthStore.save(energySample)
        } catch {
            print("Failed to save workout: \(error)")
        }
    }

    func getTodaySteps() async -> Int {
        guard isAuthorized else { return 0 }

        let stepsType = HKQuantityType(.stepCount)
        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now)

        do {
            let result = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Double, Error>) in
                let query = HKStatisticsQuery(
                    quantityType: stepsType,
                    quantitySamplePredicate: predicate,
                    options: .cumulativeSum
                ) { _, statistics, error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        let steps = statistics?.sumQuantity()?.doubleValue(for: .count()) ?? 0
                        continuation.resume(returning: steps)
                    }
                }
                self.healthStore.execute(query)
            }
            return Int(result)
        } catch {
            return 0
        }
    }
}

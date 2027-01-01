//
//  HealthKitManager.swift
//  SmartSteps-SwiftUI
//
//  Created by Rohan Patel on 10/29/26.
//

import Foundation
import HealthKit

enum SSError: LocalizedError {
    case authNotDetermined
    case sharingDenied(quantityType: String)
    case noData
    case unableToCompleteRequest
    case invalidTextInputValue

    var errorDescription: String? {
        switch self {
        case .authNotDetermined:
            "Need Access to Health Data"
        case .sharingDenied:
            "No Write Access"
        case .noData:
            "No Data"
        case .unableToCompleteRequest:
            "Unable to Complete Request"
        case .invalidTextInputValue:
            "Invalid Text Input"
        }
    }

    var failureReason: String {
        switch self {
        case .authNotDetermined:
            "You have not given access to your Health Data. Please go to Settings > Health > Data Access & Devices."
        case .sharingDenied(let quantityType):
            "You have denied access to upload your \(quantityType) data.\n\nYou can change this in Settings > Health > Data Access & Devices."
        case .noData:
            "There is no data for this Health statistic."
        case .unableToCompleteRequest:
            "We are unable to complete your request at this time.\n\nPlease try again later or contact support."
        case .invalidTextInputValue:
            "Must be a numeric value with a maximum of one decimal place."
        }
    }
}

@Observable class HealthKitManager {

    let store = HKHealthStore()
    let healthDataTypes: Set = [HKQuantityType(.stepCount), HKQuantityType(.bodyMass)]

    var stepData: [HealthMetric] = []
    var weightData: [HealthMetric] = []
    var weightDataForDifferentials: [HealthMetric] = []

    func getStepCount() async throws{

        guard store.authorizationStatus(for: HKQuantityType(.stepCount)) != .notDetermined else {
            throw SSError.authNotDetermined
        }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let endDate = calendar.date(byAdding: .day, value: 1, to: today)!
        let startDate = calendar.date(byAdding: .day, value: -28, to: endDate)

        let queryPredicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate)
        let samplePredicate = HKSamplePredicate.quantitySample(type: HKQuantityType(.stepCount), predicate: queryPredicate)
        let sumOfStepsQuery = HKStatisticsCollectionQueryDescriptor(predicate: samplePredicate,
                                                                    options: .cumulativeSum, anchorDate: endDate,
                                                                    intervalComponents: .init(day: 1))

        do {
            let stepStatisticsCollection = try await sumOfStepsQuery.result(for: store)
            stepData = stepStatisticsCollection.statistics().map({ stepStatistic in
                let steps = stepStatistic.sumQuantity()?.doubleValue(for: .count()) ?? 0
                return HealthMetric(date: stepStatistic.startDate, value: steps)
            })
        } catch HKError.errorNoData {
            throw SSError.noData
        } catch {
            throw SSError.unableToCompleteRequest
        }

        //simplified alternate version of map iteration

        /* var result: [HealthMetric] = []
        for statistic in stepStatisticsCollection.statistics() {
            let steps = statistic.sumQuantity()?.doubleValue(for: .count()) ?? 0
            result.append(HealthMetric(date: statistic.startDate, value: steps))
        }
        stepData = result */
    }

    func getWeightData() async throws {

        guard store.authorizationStatus(for: HKQuantityType(.bodyMass)) != .notDetermined else {
            throw SSError.authNotDetermined
        }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let endDate = calendar.date(byAdding: .day, value: 1, to: today)!
        let startDate = calendar.date(byAdding: .day, value: -28, to: endDate)

        let queryPredicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate)
        let samplePredicate = HKSamplePredicate.quantitySample(type: HKQuantityType(.bodyMass), predicate: queryPredicate)
        let weightQuery = HKStatisticsCollectionQueryDescriptor(predicate: samplePredicate,
                                                                options: .mostRecent,
                                                                anchorDate: endDate,
                                                                intervalComponents: .init(day: 1))

        do {
            let weightStatisticsCollection = try await weightQuery.result(for: store)

            weightData = weightStatisticsCollection.statistics().map({ weightStatistic in
                let weight = weightStatistic.mostRecentQuantity()?.doubleValue(for: .pound()) ?? 0
                return HealthMetric(date: weightStatistic.startDate, value: weight)
            })
        } catch HKError.errorNoData {
            throw SSError.noData
        } catch {
            throw SSError.unableToCompleteRequest
        }
    }

    func getWeightDataForDifferentials() async throws {

        guard store.authorizationStatus(for: HKQuantityType(.bodyMass)) != .notDetermined else {
            throw SSError.authNotDetermined
        }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let endDate = calendar.date(byAdding: .day, value: 1, to: today)!
        let startDate = calendar.date(byAdding: .day, value: -29, to: endDate)

        let queryPredicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate)
        let samplePredicate = HKSamplePredicate.quantitySample(type: HKQuantityType(.bodyMass), predicate: queryPredicate)
        let weightQuery = HKStatisticsCollectionQueryDescriptor(predicate: samplePredicate,
                                                                options: .mostRecent,
                                                                anchorDate: endDate,
                                                                intervalComponents: .init(day: 1))

        do {
            let weightStatisticsCollection = try await weightQuery.result(for: store)

            weightDataForDifferentials = weightStatisticsCollection.statistics().map({ weightStatistic in
                let weight = weightStatistic.mostRecentQuantity()?.doubleValue(for: .pound()) ?? 0
                return HealthMetric(date: weightStatistic.startDate, value: weight)
            })
        } catch HKError.errorNoData {
            throw SSError.noData
        } catch {
            throw SSError.unableToCompleteRequest
        }
    }

    func addStepsData(for date: Date, value: Double) async throws {
        let status = store.authorizationStatus(for: HKQuantityType(.stepCount))
        switch status {
            case .notDetermined:
                throw SSError.authNotDetermined
            case .sharingDenied:
                throw SSError.sharingDenied(quantityType: "steps count")
            case .sharingAuthorized:
                break
            @unknown default:
                break
        }
        let stepQuantity = HKQuantity(unit: .count(), doubleValue: value)
        let stepSample = HKQuantitySample(type: HKQuantityType(.stepCount), quantity: stepQuantity, start: date, end: date)
        do{
            try await store.save(stepSample)
        } catch {
            throw SSError.unableToCompleteRequest
        }
    }


    func addWeightData(for date: Date, value: Double) async throws {

        let status = store.authorizationStatus(for: HKQuantityType(.bodyMass))

        switch status {
        case .notDetermined:
            throw SSError.authNotDetermined
        case .sharingDenied:
            throw SSError.sharingDenied(quantityType: "weight data")
        case .sharingAuthorized:
            break
        @unknown default:
            break
        }

        let weightQuantity = HKQuantity(unit: .pound(), doubleValue: value)
        let weightSample = HKQuantitySample(type: HKQuantityType(.bodyMass), quantity: weightQuantity, start: date, end: date)

        do{
            try await store.save(weightSample)
        } catch {
            throw SSError.unableToCompleteRequest
        }
    }

#if DEBUG
    func addMockData() async {

        var mockData: [HKQuantitySample] = []

        for i in 0..<28 {
            let stepQuantity = HKQuantity(unit: .count(), doubleValue: .random(in: 5000...20000))
            let weightQuantity = HKQuantity(unit: .pound(), doubleValue: .random(in: (160 + Double(i/3)...165 + Double(i/3))))

            let startDate = Calendar.current.date(byAdding: .day, value: -i, to: .now)!
            let endDate = Calendar.current.date(byAdding: .day, value: -i, to: .now)!

            let stepSample = HKQuantitySample(type: HKQuantityType(.stepCount), quantity: stepQuantity, start: startDate, end: endDate)
            let weightSample = HKQuantitySample(type: HKQuantityType(.bodyMass), quantity: weightQuantity, start: startDate, end: endDate)

            mockData.append(stepSample)
            mockData.append(weightSample)
        }

        try! await store.save(mockData)
        print("🔥 mock data written")
    }
#endif
}

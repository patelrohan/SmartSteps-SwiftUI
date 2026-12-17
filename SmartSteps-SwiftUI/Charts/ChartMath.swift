//
//  ChartMath.swift
//  SmartSteps-SwiftUI
//
//  Created by Rohan Patel on 11/10/26.
//

import Foundation
import Algorithms

struct ChartMath{

    static func avgWeekdayStepsCount(for metric: [HealthMetric]) -> [WeekdayChartData] {

        let sortedByWeekday = metric.sorted { $0.date.weekdayInt < $1.date.weekdayInt }
        let weekdayArray = sortedByWeekday.chunked { $0.date.weekdayInt == $1.date.weekdayInt }

        var weekdayChartData: [WeekdayChartData] = []

        for array in weekdayArray {
            guard let firstValue = array.first else { continue }
            let total = array.reduce(0) { $0 + $1.value }
            let avgSteps = total/Double(array.count)
            weekdayChartData.append(.init(date: firstValue.date, value: avgSteps))
        }
        return weekdayChartData
    }

    static func avgDailyWeightDiff(for unsortedWeights: [HealthMetric]) -> [WeekdayChartData] {

        /* Fewer than 2 weights means there are no differences to calculate
          (also prevents the invalid 1..<0 range below when the data hasn't loaded yet)*/
        guard unsortedWeights.count > 1 else { return [] }

        // Oldest first, so "weights[i] - weights[i-1]" is always "newer minus older",
        // regardless of the order the caller passes the data in
        let weights = unsortedWeights.sorted { $0.date < $1.date }

        var diffValues: [(date: Date, value: Double)] = []
        var weekdayChartData: [WeekdayChartData] = []

        for i in 1..<weights.count{

            let date = weights[i].date
            let diff = weights[i].value - weights[i-1].value
            diffValues.append((date: date, value: diff))
        }

        let sortedByWeekday = diffValues.sorted { $0.date.weekdayInt < $1.date.weekdayInt }
        let weekdayArray = sortedByWeekday.chunked { $0.date.weekdayInt == $1.date.weekdayInt }

        // The chart's x-axis is date based, so place each weekday in one fixed Sunday-first week.
        // Otherwise the axis starts on whichever weekday happens to have the earliest date in the data.
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let sunday = calendar.date(byAdding: .day, value: -(today.weekdayInt - 1), to: today)!

        for array in weekdayArray {
            guard let firstValue = array.first else { continue }

            let totalWeight = array.reduce(0) { $0 + $1.value }
            let avgWeightDifference = totalWeight/Double(array.count)
            let weekdayDate = calendar.date(byAdding: .day, value: firstValue.date.weekdayInt - 1, to: sunday)!

            weekdayChartData.append(.init(date: weekdayDate, value: avgWeightDifference))
        }
        return weekdayChartData
    }
}

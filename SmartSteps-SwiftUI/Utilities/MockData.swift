//
//  MockData.swift
//  SmartSteps-SwiftUI
//
//  Created by Rohan Patel on 12/10/26.
//

import Foundation

struct MockData{
    static var mockStepData: [HealthMetric] {
        var array: [HealthMetric] = []

        for i in 0..<28{
            let metric = HealthMetric(date: Calendar.current.date(byAdding: .day, value: -i, to: .now)!,
                                      value: .random(in: 4000...20000))
            array.append(metric)
        }
        return array
    }

    static var mockWeightData: [HealthMetric] {
        var array: [HealthMetric] = []

        for i in 0..<28{
            let metric = HealthMetric(date: Calendar.current.date(byAdding: .day, value: -i, to: .now)!,
                                      value: .random(in: (160 + Double(i/3)...165 + Double(i/3))))
            array.append(metric)
        }
        return array
    }
}

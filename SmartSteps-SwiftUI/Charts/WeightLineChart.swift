//
//  WeightLineChart.swift
//  SmartSteps-SwiftUI
//
//  Created by Rohan Patel on 12/10/26.
//

import SwiftUI
import Charts

struct WeightLineChart: View {

    var selectedStat: HealthMetricContext
    var chartData: [HealthMetric]

    var body: some View {
        VStack{
            NavigationLink(value: selectedStat) {
                HStack{
                    VStack(alignment: .leading) {
                        Label("Weight", systemImage: "figure.walk")
                            .font(.title3)
                            .bold()
                            .foregroundStyle(.purple)
                        Text("Avg: 165lbs")
                            .font(.caption)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
            }
            .padding(.bottom,12)

            Chart{
                ForEach(chartData){ weights in

                    AreaMark(x: .value("Day", weights.date, unit: .day),
                             y: .value("Weight", weights.value))
                    .foregroundStyle(Gradient(colors: [.purple.opacity(0.5), .clear]))

                    LineMark(x: .value("Day", weights.date, unit: .day),
                             y: .value("Weight", weights.value))
                }
            }
            .frame(height: 150)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
    }
}

#Preview {
    WeightLineChart(selectedStat: .weight, chartData: MockData.mockWeightData)
}

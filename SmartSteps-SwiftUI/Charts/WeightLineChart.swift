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
    var minValue: Double {
        chartData.map{$0.value}.min() ?? 0
    }

    var body: some View {
        VStack{
            NavigationLink(value: selectedStat) {
                HStack{
                    VStack(alignment: .leading) {
                        Label("Weight", systemImage: "figure.walk")
                            .font(.title3)
                            .bold()
                            .foregroundStyle(.indigo)
                        Text("Avg: 165lbs")
                            .font(.caption)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
            }
            .padding(.bottom,12)

            Chart{

                RuleMark(y: .value("Goal", 155))
                    .foregroundStyle(.indigo)
                    .lineStyle(.init(lineWidth: 1, dash: [5]))

                ForEach(chartData){ weight in
                    AreaMark(x: .value("Day", weight.date, unit: .day),
                             yStart: .value("Weight", weight.value),
                             yEnd: .value("Min Weight", minValue))
                    .foregroundStyle(Gradient(colors: [.indigo.opacity(0.5), .clear]))

                    LineMark(x: .value("Day", weight.date, unit: .day),
                             y: .value("Weight", weight.value))
                    .foregroundStyle(.indigo)
                    .interpolationMethod(.monotone)
                    .symbol(.circle)
                }
            }
            .frame(height: 150)

            .chartYScale(domain: .automatic(includesZero: false))

            .chartXAxis{
                AxisMarks {
                    AxisValueLabel(format: .dateTime.month(.defaultDigits).day())
                    AxisGridLine()
                }
            }

            .chartYAxis {
                AxisMarks{ value in
                    AxisGridLine()
                        .foregroundStyle(Color.secondary.opacity(0.3))
                    AxisValueLabel()
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
    }
}

#Preview {
    WeightLineChart(selectedStat: .weight, chartData: MockData.mockWeightData)
}

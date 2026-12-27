//
//  WeightLineChart.swift
//  SmartSteps-SwiftUI
//
//  Created by Rohan Patel on 12/10/26.
//

import SwiftUI
import Charts

struct WeightLineChart: View {

    @State private var selectedRawDate: Date?
    @State private var selectedDay: Date?

    var selectedStat: HealthMetricContext
    var weightData: [HealthMetric]

    var minValue: Double {
        weightData.map{$0.value}.min() ?? 0
    }

    var selectedHealthMetric: HealthMetric? {
        guard let selectedRawDate else { return nil }
        return weightData.first {
            Calendar.current.isDate(selectedRawDate, inSameDayAs: $0.date)
        }
    }

    var avgWeight: Double {
        guard !weightData.isEmpty else { return 0}
        return weightData.map{$0.value}
            .reduce(0){ $0 + $1 } / Double(weightData.count)
    }

    var body: some View {
        VStack{
            NavigationLink(value: selectedStat) {
                HStack{
                    VStack(alignment: .leading) {
                        Label("Weight", systemImage: "figure")
                            .font(.title3)
                            .bold()
                            .foregroundStyle(.indigo)
                        Text("Avg: \(avgWeight, format: .number.precision(.fractionLength(0...1))) lbs")
                            .font(.caption)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
            }
            .padding(.bottom,12)

            if weightData.isEmpty{
                EmptyChartView(systemImageName: "chart.line.downtrend.xyaxis", title: "No Data", description: "There is no weight data from the Health App.")
            }
            else{
                Chart{

                    if let selectedHealthMetric{
                        RuleMark(x: .value("Selected Weight", selectedHealthMetric.date, unit: .day))
                            .foregroundStyle(Color.secondary.opacity(0.3))
                            .offset(y: -10)
                            .annotation(position: .top,
                                        spacing: 0,
                                        overflowResolution: .init(x: .fit(to: .chart), y: .disabled)){
                                annotationView
                            }

                    }

                    RuleMark(y: .value("Goal", 155))
                        .foregroundStyle(.indigo)
                        .lineStyle(.init(lineWidth: 1, dash: [5]))

                    ForEach(weightData){ weight in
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

                .chartXSelection(value: $selectedRawDate)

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
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
        .sensoryFeedback(.selection, trigger: selectedDay)
        .onChange(of: selectedRawDate) { oldValue, newValue in
            if (oldValue?.weekdayInt != newValue?.weekdayInt) {
                selectedDay = newValue
            }
        }
    }

    var annotationView: some View {
        VStack(alignment: .leading) {
            Text(selectedHealthMetric?.date ?? .now, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day() )
                .font(.caption)

            Text(selectedHealthMetric?.value ?? 0, format: .number.precision(.fractionLength(1)))
                .bold()
                .foregroundStyle(.indigo)
        }
        .padding(10)
        .background {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color(.secondarySystemBackground))
                .shadow(color: .secondary.opacity(0.3), radius: 2, x: 1, y: 1)
        }
    }
}

#Preview {
    WeightLineChart(selectedStat: .weight, weightData: MockData.mockWeightData)
}

//
//  WeightDiffBarChart.swift
//  SmartSteps-SwiftUI
//
//  Created by Rohan Patel on 12/16/26.
//

import SwiftUI
import Charts

struct WeightDiffBarChart: View {

    @State private var rawSelectedDate: Date?
    @State private var selectedDay: Date?

    var weightDiffData: [WeekdayChartData]
    var selectedData: WeekdayChartData? {
        guard let rawSelectedDate else { return nil }
        return weightDiffData.first {
            Calendar.current.isDate(rawSelectedDate, inSameDayAs: $0.date)
        }
    }

    var body: some View {
        VStack(alignment: .leading){
            VStack(alignment: .leading) {

                Label("Avg Weight Change", systemImage: "figure")
                    .font(.title3.bold())
                    .foregroundStyle(.indigo)

                Text("Per Weekday (Last 28 Days)")
                    .font(.caption)
            }

            if weightDiffData.isEmpty{
                EmptyChartView(systemImageName: "chart.bar", title: "No Data", description: "There is no weight data from the Health App.")
            }
            else{
                Chart{
                    if let selectedData {
                        RuleMark(x: .value("Selected Day", selectedData.date, unit: .day))
                            .foregroundStyle(Color.secondary.opacity(0.3))
                            .offset(y: -10)
                            .annotation(position: .top,
                                        spacing: 0,
                                        overflowResolution: .init(x: .fit(to: .chart),
                                                                  y: .disabled)) {
                                annotationView
                            }
                    }

                    ForEach(weightDiffData) { weightDiff in
                        BarMark(x: .value("Day", weightDiff.date, unit: .day),
                                y: .value("Weight", weightDiff.value))
                        .foregroundStyle(weightDiff.value >= 0 ? Color.indigo : Color.mint)
                        .opacity((rawSelectedDate == nil || weightDiff.date == selectedData?.date) ? 1 : 0.3)
                    }

                }
                .frame(height: 150)
                .chartXSelection(value: $rawSelectedDate.animation(.easeInOut))
                .chartXAxis{
                    AxisMarks(values: .stride(by: .day)) {
                        AxisValueLabel(format: .dateTime.weekday(), centered: true)
                    }
                }
            }
        }
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground))
        }
        .backgroundStyle(.background.secondary)
        .sensoryFeedback(.selection, trigger: selectedDay)
        .onChange(of: rawSelectedDate) { oldValue, newValue in
            if (oldValue?.weekdayInt != newValue?.weekdayInt) {
                selectedDay = newValue
            }
        }
    }

    var annotationView: some View {
        VStack(alignment: .leading) {
            // Values are per-weekday averages, so show the weekday rather than a specific date
            Text(selectedData?.date ?? .now, format: .dateTime.weekday(.wide))
                .font(.footnote.bold())
                .foregroundStyle(.secondary)

            Text(selectedData?.value ?? 0, format: .number.precision(.fractionLength(1)).sign(strategy: .always()))
                .bold()
                .foregroundStyle((selectedData?.value ?? 0) >= 0 ? Color.indigo : Color.mint)
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 4)
            .fill(Color(.secondarySystemBackground)))
        .shadow(color: .secondary.opacity(0.3), radius: 2, x: 1, y: 1)
    }
}

#Preview {
    WeightDiffBarChart(weightDiffData: ChartMath.avgDailyWeightDiff(for: MockData.mockWeightData))
}

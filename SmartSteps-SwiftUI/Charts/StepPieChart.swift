//
//  StepPieChart.swift
//  SmartSteps-SwiftUI
//
//  Created by Rohan Patel on 11/10/26.
//

import SwiftUI
import Charts

struct StepPieChart: View {

    @State private var rawSelectedValue: Double? = 0
    @State private var selectedDay: Date?

    var selectedWeekDay: WeekdayChartData? {
        guard let rawSelectedValue else { return nil }
        var total = 0.0

        return chartData.first{
            total += $0.value
            return rawSelectedValue <= total
        }
    }

    var chartData: [WeekdayChartData] = []

    var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading) {
                Label("Averages", systemImage: "calendar")
                    .font(.title3.bold())
                    .foregroundStyle(.mint)

                Text("Last 28 Days")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }.foregroundStyle(.tertiary)
                .padding(.bottom, 12)

            Chart{
                ForEach(chartData) { weekday in
                    SectorMark(angle: .value("Average Steps", weekday.value),
                               innerRadius: .ratio(0.65),
                               outerRadius: selectedWeekDay?.date.weekdayInt == weekday.date.weekdayInt ? 140 : 110,
                               angularInset: 1)
                    .foregroundStyle(.mint)
                    .cornerRadius(4)
                    .opacity(selectedWeekDay?.date.weekdayInt == weekday.date.weekdayInt ? 1.0 : 0.3)
                }
            }
            .chartAngleSelection(value: $rawSelectedValue.animation(.easeInOut))
            .frame(height: 240)
            .chartBackground { proxy in
                GeometryReader { geo in
                    if let plotFrame = proxy.plotFrame{
                        let frame = geo[plotFrame]
                        if let selectedWeekDay{
                            VStack{
                                Text(selectedWeekDay.date.weekdayTitle)
                                    .font(.title3.bold())
                                    .animation(nil, value: selectedWeekDay.date)
                                Text(selectedWeekDay.value, format: .number.precision(.fractionLength(0)))
                                    .fontWeight(.medium)
                                    .foregroundStyle(.secondary)
                                    .contentTransition(.numericText())
                            }
                            .position(x: frame.midX, y: frame.midY)
                        }
                    }
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
        .sensoryFeedback(.selection, trigger: selectedDay)
        .onChange(of: selectedWeekDay) { oldValue, newValue in

            guard let oldValue, let newValue else { return }

            if oldValue.date.weekdayInt != newValue.date.weekdayInt {
                selectedDay = newValue.date
            }
        }
    }
}

#Preview {
    StepPieChart(chartData: ChartMath.avgWeekdayStepsCount(for: MockData.mockStepData))
}

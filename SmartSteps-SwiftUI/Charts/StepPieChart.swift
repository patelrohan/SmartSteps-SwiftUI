//
//  StepPieChart.swift
//  SmartSteps-SwiftUI
//
//  Created by Rohan Patel on 11/10/26.
//

import SwiftUI
import Charts

struct StepPieChart: View {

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
            //Spacer()
                .padding(.bottom, 12)

            Chart{
                ForEach(chartData) { weekday in
                    //SectorMark(angle: .value("Avg Steps", weekday.value))
                    SectorMark(angle: .value("Average Steps", weekday.value),
                               innerRadius: .ratio(0.6),
                               angularInset: 1)
                    .foregroundStyle(.mint)
                    .cornerRadius(4)
                }
            }
            .frame(height: 240)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
    }
}

#Preview {
    StepPieChart(chartData: ChartMath.avgWeekdayStepsCount(for: HealthMetric.mockData))
}

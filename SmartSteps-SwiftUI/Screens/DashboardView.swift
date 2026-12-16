import SwiftUI
import Charts

enum HealthMetricContext: CaseIterable, Identifiable {
    case steps, weight

    var id: Self { self }

    var title: String {
        switch self {
        case .steps:
            return "Steps"

        case .weight:
            return "Weight"
        }
    }
}

struct DashboardView: View {

    @AppStorage("hasSeenPermissionScreen") private var hasSeenPermissionScreen = false

    @Environment(HealthKitManager.self) private var hkManager

    @State private var isShowingPermissionScreen = false
    @State private var selectedStat: HealthMetricContext = .steps

    var isSteps: Bool { selectedStat == .steps }

    var body: some View {

        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    Picker("Selected Stat", selection: $selectedStat) {
                        ForEach(HealthMetricContext.allCases) { metric in
                            Text(metric.title)
                        }
                    }.pickerStyle(.segmented)

                    switch selectedStat {
                    case .steps:
                        StepBarChart(selectedStat: selectedStat, stepData: hkManager.stepData)
                        StepPieChart(chartData: ChartMath.avgWeekdayStepsCount(for: hkManager.stepData))
                    case .weight:
                        WeightLineChart(selectedStat: selectedStat, chartData: hkManager.weightData)
                        WeightDiffBarChart(weightDiffData: ChartMath.avgDailyWeightDiff(for: hkManager.weightDataForDifferentials))
                    }
                }
            }
            .padding()
            .task {
                await hkManager.getStepCount()
                await hkManager.getWeightData()
                await hkManager.getWeightDataForDifferentials()
                #if DEBUG
                // await hkManager.addMockData()
                #endif
                isShowingPermissionScreen = !hasSeenPermissionScreen
            }
            .navigationTitle("Dashboard")
            .navigationDestination(for: HealthMetricContext.self) { metric in
                HealthDataListView(metric: metric)
            }
            .sheet(isPresented: $isShowingPermissionScreen) {
                //TODO: Fetch health data on dismiss
            } content: {
                HealthKitPermissionView(hasSeenHealthKitPermissionView: $hasSeenPermissionScreen)
            }
        }
        .tint(isSteps ? .mint : .indigo)
    }
}

#Preview {
    DashboardView()
        .environment(HealthKitManager())
}

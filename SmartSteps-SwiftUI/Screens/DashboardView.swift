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
                do{
                    try await hkManager.getStepCount()
                    try await hkManager.getWeightData()
                    try await hkManager.getWeightDataForDifferentials()
                } catch SSError.authNotDetermined {
                    isShowingPermissionScreen = true
                } catch SSError.noData {
                    print("📀 No Data Found")
                } catch SSError.sharingDenied(let quantityType) {
                    print("❌ Sharing denied for \(quantityType)")
                } catch {
                    print("❌ Failed to load data!")
                }

                #if DEBUG
                //await hkManager.addMockData()
                #endif
                //TODO: alertview popup
            }
            .navigationTitle("Dashboard")
            .navigationDestination(for: HealthMetricContext.self) { metric in
                HealthDataListView(metric: metric)
            }
            .sheet(isPresented: $isShowingPermissionScreen) {
                //TODO: Fetch health data on dismiss
            } content: {
                HealthKitPermissionView()
            }
        }
        .tint(isSteps ? .mint : .indigo)
    }
}

#Preview {
    DashboardView()
        .environment(HealthKitManager())
}

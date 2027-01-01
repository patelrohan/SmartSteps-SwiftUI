//
//  HealthDataListView.swift
//  SmartSteps-SwiftUI
//
//  Created by Rohan Patel on 10/28/26.
//

import SwiftUI

struct HealthDataListView: View {

    @Environment(HealthKitManager.self) private var hkManager

    @State private var isShowingAddData = false
    @State private var addDataDate = Date.now
    @State private var valueToAdd: String = ""
    @State private var isShowingAlert = false
    @State private var setHKDataError: SSError = .unableToCompleteRequest

    var metric: HealthMetricContext

    var listData: [HealthMetric] {
        metric == .steps ? hkManager.stepData : hkManager.weightData
    }

    var body: some View {
        List(listData.reversed()) { data in
            HStack {
                Text(data.date, format: .dateTime.month().day().year())
                Spacer()
                Text(data.value, format: .number.precision(.fractionLength(metric == .steps ? 0 : 2)))
            }
        }
        .navigationTitle(metric.title)
        .sheet(isPresented: $isShowingAddData) {
            addDataView
        }
        .toolbar {
            Button("Add Data", systemImage: "plus") {
                isShowingAddData = true
            }
        }
    }

    var addDataView: some View {
        NavigationStack {
            Form {
                DatePicker("Date", selection: $addDataDate, displayedComponents: .date)

                HStack {
                    Text(metric.title)
                    Spacer()
                    TextField("Value", text: $valueToAdd)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 160)
                        .keyboardType(metric == .steps ? .numberPad : .decimalPad)
                        .onChange(of: valueToAdd) { _, newValue in
                            valueToAdd = sanitize(newValue)
                        }
                }
            }
            .navigationTitle(metric.title)
            .alert(isPresented: $isShowingAlert, error: setHKDataError) { setError in
                switch setError {
                case .invalidTextInputValue, .authNotDetermined, .noData, .unableToCompleteRequest:
                    EmptyView()
                case .sharingDenied(_):
                    Button("Settings") {
                        UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
                    }
                    Button("Cancel", role: .cancel) {}
                }
            } message: { setError in
                Text(setError.failureReason)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add Data") {
                        guard let value = Double(valueToAdd) else {
                            setHKDataError = .invalidTextInputValue
                            isShowingAlert = true
                            return
                        }
                        Task{
                            if metric == .steps{
                                do {
                                    try await hkManager.addStepsData(for: addDataDate, value: value)
                                    try await hkManager.getStepCount()
                                    isShowingAddData = false
                                } catch SSError.sharingDenied(let quantityType){
                                    setHKDataError = .sharingDenied(quantityType: quantityType)
                                    isShowingAlert = true
                                } catch {
                                    setHKDataError = .unableToCompleteRequest
                                    isShowingAlert = true
                                }
                            }
                            else{
                                do{
                                    try await hkManager.addWeightData(for: addDataDate, value: value)
                                    try await hkManager.getWeightData()
                                    try await hkManager.getWeightDataForDifferentials()
                                    isShowingAddData = false
                                } catch SSError.sharingDenied(let quantityType){
                                    setHKDataError = .sharingDenied(quantityType: quantityType)
                                    isShowingAlert = true
                                } catch {
                                    setHKDataError = .unableToCompleteRequest
                                    isShowingAlert = true
                                }
                            }
                        }
                    }
                }

                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        isShowingAddData = false
                    }
                }
            }
        }
    }

    /// Strips anything but digits, plus one decimal point for weight.
    private func sanitize(_ text: String) -> String {
        let allowsDecimal = metric != .steps
        var hasDecimal = false
        var result = ""

        // Some locales show a comma on the decimal pad, so treat it as a decimal point
        for character in text.replacingOccurrences(of: ",", with: ".") {
            if character.isASCII && character.isNumber {
                result.append(character)
            } else if character == "." && allowsDecimal && !hasDecimal {
                hasDecimal = true
                result.append(character)
            }
        }
        return result
    }
}

#Preview {
    NavigationStack {
        HealthDataListView(metric: .weight)
    }.environment(HealthKitManager())
}

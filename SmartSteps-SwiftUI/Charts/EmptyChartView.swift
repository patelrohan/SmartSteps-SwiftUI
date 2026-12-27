//
//  EmptyChartView.swift
//  SmartSteps-SwiftUI
//
//  Created by Rohan Patel on 12/27/26.
//

import SwiftUI

struct EmptyChartView: View {

    let systemImageName: String
    let title: String
    let description: String

    var body: some View {
        ContentUnavailableView {
            Image(systemName: systemImageName)
                .resizable()
                .frame(width: 32, height: 32)
                .padding(.bottom, 8)

            Text(title)
                .font(.callout)

            //Text("There is no step count data from the Health App.")
            Text(description)
                .font(.footnote)
        }
        .foregroundStyle(.secondary)
        .offset(y: -12)
    }
}

#Preview {
    EmptyChartView(systemImageName: "chart.bar", title: "No Data", description: "There is no step count data from the Health App.")
}

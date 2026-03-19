//
//  ContentView.swift
//  Practice
//
//  Created by Hafizur Rahman on 18/3/26.
//

import SwiftUI

enum Tabs: String, CaseIterable, RawRepresentable {
    case alarm, timer
}

struct RiseUpView: View {
    @State private var isAddAlarmIsOpen: Bool = false
    @AppStorage("selectedTab") private var selectedTab: Tabs = .alarm

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Alarm", systemImage: "alarm", value: Tabs.alarm) {
                List {
                    ForEach(1...100, id: \.self) {
                        Text("\($0)")
                    }
                }
            }
            Tab("Timer", systemImage: "timer", value: Tabs.timer) {
                Text("Timer")
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .tabViewBottomAccessory { bottomAccessory }
        .sheet(isPresented: $isAddAlarmIsOpen) { AddAlarmView() }
    }

    // TabViewBottomAccessory
    @ViewBuilder
    var bottomAccessory: some View {
        switch selectedTab {
        case .alarm:
            Button { isAddAlarmIsOpen = true } label: {
                HStack {
                    Text("New Alarm")
                    Spacer()
                    Image(systemName: "plus.circle")
                }
                .padding([.leading, .trailing], 20)
                .frame(maxWidth: .infinity)
            }
        case .timer:
            Text("Timer")
        }
    }
}

#Preview {
    RiseUpView()
        .preferredColorScheme(.dark)
        .tint(.white)
}

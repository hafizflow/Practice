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
    
    @State private var toast: ToastData? = nil
    
    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Alarm", systemImage: "alarm", value: Tabs.alarm) {
                NavigationStack {
                    Text("Alarm")
                        .navigationTitle("Rise Up")
                }
            }
            Tab("Timer", systemImage: "timer", value: Tabs.timer) {
                Text("Timer")
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .tabViewBottomAccessory { bottomAccessory }
        .sheet(isPresented: $isAddAlarmIsOpen) { AddAlarmView() }
        .toast($toast)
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
            Button("Show Toast") {
                withAnimation {
                    toast = ToastData(icon: "alarm.fill", title: "Alarm set • Rings in 1h 30m")
                }
            }
        }
    }
}

#Preview {
    RiseUpView()
        .preferredColorScheme(.dark)
        .tint(.white)
}

//
//  AlarmView.swift
//  Practice
//
//  Created by Hafizur Rahman on 18/3/26.
//

import AlarmKit
import SwiftUI

enum Weekday: Int, CaseIterable, Identifiable {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday
    
    var id: Int { rawValue }
    
    var label: String {
        switch self {
        case .sunday: "Sunday"
        case .monday: "Monday"
        case .tuesday: "Tuesday"
        case .wednesday: "Wednesday"
        case .thursday: "Thursday"
        case .friday: "Friday"
        case .saturday: "Saturday"
        }
    }
    
    var short: String { String(label.prefix(3)) }
}

struct AddAlarmView: View {
    @Environment(\.dismiss) var dismiss
    
    @State private var isValidAlarm: Bool = false
    @State private var isAuthorized: Bool = true
    @State private var scheduledDate: Date = .now
    
    @State private var isSnoozeOn: Bool = true
    @State private var isSnoozeDurationTap: Bool = false
    @State private var snoozeDuration: Int = 5
    
    @State private var selectedDays: Set<Weekday> = []
    @State private var label: String = ""
    
    var body: some View {
        NavigationStack {
            Group {
                if isAuthorized {
                    AlarmBody()
                } else {
                    ContentUnavailableView(
                        "Not Authorized",
                        systemImage: "lock.shield",
                        description: Text("Give permission to use this feature")
                    )
                }
            }
            .navigationTitle("Add Alarm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Cancel", systemImage: "multiply", role: .cancel) { dismiss() }
            }
            .safeAreaBar(edge: .bottom) {
                DoneButton().disabled(isValidAlarm).padding(.bottom, 8)
            }
        }
        .task {
            do {
                try await checkAuthorize()
            } catch {
                print(error.localizedDescription)
            }
        }
    }
    
    
    // Done Button
    @ViewBuilder
    private func DoneButton() -> some View {
        Button(role: .confirm) {
            Task {
                do {
                    dismiss()
                    try await setAlarm()
                } catch {
                    print(error.localizedDescription)
                }
            }
        } label: {
            Text("Done")
                .bold()
                .foregroundStyle(Color(isValidAlarm ? Color.secondary : .black))
                .frame(maxWidth: .infinity, maxHeight: 45)
        }
        .glassEffect(.clear.tint(isValidAlarm ? .clear : .white))
        .padding(.horizontal, 20)
    }
    
    // Alarm Body
    @ViewBuilder
    private func AlarmBody() -> some View {
        List {
            DatePicker("Time", selection: $scheduledDate, displayedComponents: [.hourAndMinute])
                .datePickerStyle(.wheel)
                .frame(height: 200)
                .labelsHidden()
            
            Section("Additional") {
                // Repeat
                NavigationLink {
                    RepeatView(selectedDays: $selectedDays)
                } label: {
                    HStack {
                        Text("Repeat")
                        Spacer()
                        Text(repeatLabel)
                            .foregroundStyle(.secondary)
                    }
                }
                
                // Label
                HStack {
                    Text("Label")
                    Spacer()
                    TextField("RiseUp", text: $label)
                        .multilineTextAlignment(.trailing)
                }
                
                // Snooze
                Toggle("Snooze", isOn: $isSnoozeOn.animation(.interactiveSpring))
                    .tint(.gray)
                
                // Snooze Duration
                if isSnoozeOn {
                    Button { withAnimation(.easeOut)
                        { isSnoozeDurationTap.toggle() }
                    } label: {
                        HStack {
                            Text("Snooze Duration")
                            Spacer()
                            Text("\(snoozeDuration) min")
                                .bold()
                        }
                    }
                }
                
                if isSnoozeDurationTap && isSnoozeOn {
                    Picker("Snooze Duration", selection: $snoozeDuration) {
                        ForEach(1...15, id: \.self) { value in
                            Text("\(value) min")
                        }
                    }
                    .pickerStyle(.wheel)
                    .labelsHidden()
                    
                }
            }
        }
        .contentMargins(.bottom, 50)
    }
    
    private var repeatLabel: String {
        if selectedDays.isEmpty { return "Never" }
        if selectedDays.count == 7 { return "Every Day" }
        if selectedDays == [.saturday, .sunday] { return "Weekends" }
        if selectedDays == [.monday, .tuesday, .wednesday, .thursday, .friday] { return "Weekdays" }
        return selectedDays
            .sorted { $0.rawValue < $1.rawValue }
            .map { $0.short }
            .joined(separator: ", ")
    }
    
    private func setAlarm() async throws {
        // Alarm
        let alert = AlarmPresentation.Alert(
            title: "Eggs are ready!",
        )
        
        // Presentation
        let presentation = AlarmPresentation(alert: alert)
        
        // Attributes
        let attribute = AlarmAttributes<CountDownAttribute>(presentation: presentation, metadata: .init(), tintColor: .white)
        
        // Schedule
        let schedule = Alarm.Schedule.fixed(scheduledDate)
        
        // Configuration
        let config = AlarmManager.AlarmConfiguration(
            schedule: schedule,
            attributes: attribute
        )
        
        // Alarm id
        let id = UUID()
        
        // Adding alarm to the system
        let _ = try await AlarmManager.shared.schedule(id: id, configuration: config)
    }
    
    private func checkAuthorize() async throws {
        switch AlarmManager.shared.authorizationState {
        case .notDetermined:
            let status = try await AlarmManager.shared.requestAuthorization()
            isAuthorized = status == .authorized
        case .authorized:
            isAuthorized = true
        case .denied:
            isAuthorized = false
        @unknown default:
            fatalError()
        }
    }
}


struct RepeatView: View {
    @Binding var selectedDays: Set<Weekday>
    
    var body: some View {
        List {
            ForEach(Weekday.allCases) { day in
                Button {
                    if selectedDays.contains(day) {
                        selectedDays.remove(day)
                    } else {
                        selectedDays.insert(day)
                    }
                } label: {
                    HStack {
                        Text(day.label)
                            .foregroundStyle(.primary)
                        Spacer()
                        if selectedDays.contains(day) {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.white)
                        }
                    }
                }
            }
        }
        .navigationTitle("Repeat")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    AddAlarmView()
}


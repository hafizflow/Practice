//
//  AlarmView.swift
//  Practice
//
//  Created by Hafizur Rahman on 18/3/26.
//

import AlarmKit
import SwiftUI

struct AddAlarmView: View {
    @Environment(\.dismiss) var dismiss
    
    @State private var isValidAlarm: Bool = false
    @State private var isAuthorized: Bool = true
    @State private var scheduledDate: Date = .now
    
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
                DoneButton().disabled(isValidAlarm)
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
            
            Section("Addional") {
                
            }
        }
    }
    
    private func setAlarm() async throws {
        // Alarm
        let alert = AlarmPresentation.Alert(
            title: "Eggs are ready!",
            //            secondaryButton: AlarmButton(text: "Repeat", textColor: .black, systemImageName: "repeat"),
            //            secondaryButtonBehavior: .countdown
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
        print("Alarm set successfully")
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

#Preview {
    AddAlarmView()
}


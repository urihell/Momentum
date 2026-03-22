import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @Bindable var nudgeManager: NudgeManager
    @State private var launchAtLogin = false
    @State private var soundEnabled = true

    var body: some View {
        Form {
            Section("Nudges") {
                Toggle("Idle reminder", isOn: $nudgeManager.idleNudgeEnabled)
                if nudgeManager.idleNudgeEnabled {
                    Stepper("After \(nudgeManager.idleThresholdMinutes) min",
                            value: $nudgeManager.idleThresholdMinutes, in: 5...60, step: 5)
                }
                Toggle("Mid-session check-in", isOn: $nudgeManager.checkInNudgeEnabled)
                Toggle("End-of-day summary", isOn: $nudgeManager.endOfDayNudgeEnabled)
                if nudgeManager.endOfDayNudgeEnabled {
                    Picker("Summary time", selection: $nudgeManager.endOfDayHour) {
                        ForEach(16...22, id: \.self) { hour in
                            Text("\(hour > 12 ? hour - 12 : hour):00 \(hour >= 12 ? "PM" : "AM")")
                        }
                    }
                }
            }

            Section("General") {
                Toggle("Completion sound", isOn: $soundEnabled)
                    .onChange(of: soundEnabled) { _, newVal in
                        SoundPlayer.enabled = newVal
                    }
                Toggle("Launch at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, newVal in
                        if newVal {
                            try? SMAppService.mainApp.register()
                        } else {
                            try? SMAppService.mainApp.unregister()
                        }
                    }
            }
        }
        .formStyle(.grouped)
        .frame(width: 300)
        .padding()
    }
}

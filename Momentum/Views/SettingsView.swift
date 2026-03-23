import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @Bindable var nudgeManager: NudgeManager
    var onDone: () -> Void
    @State private var launchAtLogin = false
    @State private var soundEnabled = true

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Settings")
                    .font(.headline)
                Spacer()
                Button("Done") { onDone() }
                    .buttonStyle(.plain)
                    .foregroundStyle(.blue)
            }
            .padding()

            Form {
                Section("Nudges") {
                    Toggle("Idle reminder", isOn: $nudgeManager.idleNudgeEnabled)
                        .tint(.green)
                    if nudgeManager.idleNudgeEnabled {
                        Stepper("After \(nudgeManager.idleThresholdMinutes) min",
                                value: $nudgeManager.idleThresholdMinutes, in: 5...60, step: 5)
                    }
                    Toggle("Mid-session check-in", isOn: $nudgeManager.checkInNudgeEnabled)
                        .tint(.green)
                    Toggle("End-of-day summary", isOn: $nudgeManager.endOfDayNudgeEnabled)
                        .tint(.green)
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
                        .tint(.green)
                        .onChange(of: soundEnabled) { _, newVal in
                            UserDefaults.standard.set(newVal, forKey: "soundEnabled")
                            SoundPlayer.enabled = newVal
                        }
                    Toggle("Launch at login", isOn: $launchAtLogin)
                        .tint(.green)
                        .onChange(of: launchAtLogin) { _, newVal in
                            if newVal {
                                try? SMAppService.mainApp.register()
                            } else {
                                try? SMAppService.mainApp.unregister()
                            }
                        }
                }

                Section {
                    Button("Quit Momentum") {
                        NSApplication.shared.terminate(nil)
                    }
                    .foregroundStyle(.red)
                }
            }
            .formStyle(.grouped)
            .toggleStyle(.switch)
        }
        .frame(width: 320, height: 450)
        .onAppear {
            launchAtLogin = SMAppService.mainApp.status == .enabled
            soundEnabled = UserDefaults.standard.object(forKey: "soundEnabled") as? Bool ?? true
            SoundPlayer.enabled = soundEnabled
        }
    }
}

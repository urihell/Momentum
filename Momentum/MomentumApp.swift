import SwiftUI
import SwiftData

@main
struct MomentumApp: App {
    init() {
        // Store schema version on first launch for future migration detection
        let key = "MomentumSchemaVersion"
        if UserDefaults.standard.integer(forKey: key) == 0 {
            UserDefaults.standard.set(SchemaVersion.current, forKey: key)
        }
    }

    var body: some Scene {
        MenuBarExtra("Momentum", systemImage: "checkmark.circle.fill") {
            PopoverView()
        }
        .menuBarExtraStyle(.window)
        .modelContainer(for: [MomentumTask.self, TimerState.self])
    }
}

import SwiftUI
import SwiftData

enum SharedContainer {
    static let instance: ModelContainer? = {
        try? ModelContainer(for: MomentumTask.self, TimerState.self)
    }()
}

@main
struct MomentumApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    private let container: ModelContainer
    @State private var nudgeManager = NudgeManager()
    @State private var focusEngine = FocusEngine()

    init() {
        let key = "MomentumSchemaVersion"
        if UserDefaults.standard.integer(forKey: key) == 0 {
            UserDefaults.standard.set(SchemaVersion.current, forKey: key)
        }

        self.container = SharedContainer.instance!

        let manager = NudgeManager()
        manager.requestPermission()
        _nudgeManager = State(initialValue: manager)
    }

    var body: some Scene {
        MenuBarExtra("Momentum", systemImage: "checkmark.circle.fill") {
            PopoverView(container: container, nudgeManager: nudgeManager, focusEngine: focusEngine)
        }
        .menuBarExtraStyle(.window)
        .modelContainer(container)
    }
}

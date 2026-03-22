import SwiftUI
import SwiftData
import ApplicationServices

@main
struct MomentumApp: App {
    private let hotkeyManager = HotkeyManager()
    private let quickCapture = QuickCaptureWindowController()
    private let container: ModelContainer
    @State private var nudgeManager = NudgeManager()
    @State private var focusEngine = FocusEngine()

    init() {
        // Store schema version on first launch for future migration detection
        let key = "MomentumSchemaVersion"
        if UserDefaults.standard.integer(forKey: key) == 0 {
            UserDefaults.standard.set(SchemaVersion.current, forKey: key)
        }

        let container = try! ModelContainer(for: MomentumTask.self, TimerState.self)
        self.container = container

        // Request notification permission
        let manager = NudgeManager()
        manager.requestPermission()
        manager.scheduleEndOfDay(streak: 0, completed: 0, remaining: 0)
        _nudgeManager = State(initialValue: manager)

        // Register global hotkey if Accessibility permission is granted
        if Self.checkAccessibilityPermission() {
            let capture = quickCapture
            let context = container.mainContext
            hotkeyManager.register { [capture] in
                let store = TaskStore(modelContext: context)
                capture.show { rawInput in
                    let parsed = InputParser.parse(rawInput)
                    _ = store.addTask(title: parsed.title, priority: parsed.priority)
                }
            }
        }
    }

    private var menuBarTitle: String {
        if focusEngine.isRunning && !focusEngine.isOnBreak {
            return focusEngine.formattedTimeRemaining
        }
        return ""
    }

    private var menuBarIcon: String {
        if focusEngine.isRunning && focusEngine.isOnBreak {
            return "pause.circle.fill"
        }
        return "checkmark.circle.fill"
    }

    var body: some Scene {
        MenuBarExtra {
            PopoverView(nudgeManager: nudgeManager, focusEngine: focusEngine)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: menuBarIcon)
                if !menuBarTitle.isEmpty {
                    Text(menuBarTitle)
                        .monospacedDigit()
                }
            }
        }
        .menuBarExtraStyle(.window)
        .modelContainer(container)
    }

    /// Checks (and optionally prompts for) Accessibility permission needed for global hotkeys.
    private static func checkAccessibilityPermission() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeRetainedValue(): true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }
}

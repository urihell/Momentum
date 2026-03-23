import AppKit
import SwiftData

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let hotkeyManager = HotkeyManager()
    private let quickCapture = QuickCaptureWindowController()

    func applicationDidFinishLaunching(_ notification: Notification) {
        hotkeyManager.register { [weak self] in
            self?.showQuickCapture()
        }
    }

    private func showQuickCapture() {
        guard let container = SharedContainer.instance else { return }
        quickCapture.show { text in
            let context = ModelContext(container)
            let descriptor = FetchDescriptor<MomentumTask>()
            let maxOrder = (try? context.fetch(descriptor).map(\.sortOrder).max()) ?? -1
            let parsed = InputParser.parse(text)
            let task = MomentumTask(title: parsed.title, priority: parsed.priority, sortOrder: (maxOrder ?? -1) + 1)
            context.insert(task)
            try? context.save()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        hotkeyManager.unregister()
    }
}

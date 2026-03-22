import SwiftUI
import AppKit

struct QuickCaptureView: View {
    @State private var input = ""
    let onSubmit: (String) -> Void
    let onCancel: () -> Void

    var body: some View {
        TextField("Add a task... (!h or !l for priority)", text: $input)
            .textFieldStyle(.plain)
            .font(.system(size: 20))
            .padding(16)
            .frame(width: 500)
            .onSubmit {
                guard !input.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                onSubmit(input)
                input = ""
            }
            .onExitCommand { onCancel() }
    }
}

final class QuickCaptureWindowController {
    private var window: NSWindow?

    func show(onSubmit: @escaping (String) -> Void) {
        if window != nil { dismiss(); return }

        let view = QuickCaptureView(
            onSubmit: { [weak self] text in
                onSubmit(text)
                self?.dismiss()
            },
            onCancel: { [weak self] in
                self?.dismiss()
            }
        )

        let hostingView = NSHostingView(rootView: view)
        let win = NSWindow(
            contentRect: .zero,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        win.contentView = hostingView
        win.isOpaque = false
        win.backgroundColor = .clear
        win.level = .floating
        win.center()
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        window = win
    }

    func dismiss() {
        window?.orderOut(nil)
        window = nil
    }
}

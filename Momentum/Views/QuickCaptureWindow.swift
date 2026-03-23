import SwiftUI
import AppKit

struct QuickCaptureView: View {
    @State private var input = ""
    let onSubmit: (String) -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "bolt.fill")
                    .foregroundStyle(.blue)
                    .font(.system(size: 18))
                TextField("Add a task... (!h or !l for priority)", text: $input)
                    .textFieldStyle(.plain)
                    .font(.system(size: 20))
            }
            .padding(16)

            HStack {
                Text("⌘⇧M")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Spacer()
                Text("Enter to add · Esc to cancel")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
        }
        .frame(width: 500)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.thickMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(.blue.opacity(0.4), lineWidth: 1.5)
                )
                .shadow(color: .black.opacity(0.4), radius: 30, y: 10)
        )
            .onSubmit {
                guard !input.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                onSubmit(input)
                input = ""
            }
            .onExitCommand { onCancel() }
    }
}

private class KeyableWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

final class QuickCaptureWindowController {
    private var window: NSWindow?
    private var eventMonitor: Any?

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
        hostingView.frame = NSRect(x: 0, y: 0, width: 520, height: 90)

        let win = KeyableWindow(
            contentRect: NSRect(x: 0, y: 0, width: 520, height: 90),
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

        // Focus the text field by finding the NSTextField in the hosting view
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            NSApp.activate(ignoringOtherApps: true)
            win.makeKeyAndOrderFront(nil)
            if let textField = Self.findTextField(in: hostingView) {
                win.makeFirstResponder(textField)
            }
        }

        // Dismiss on click outside
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDown) { [weak self] _ in
            self?.dismiss()
        }

        window = win
    }

    private static func findTextField(in view: NSView) -> NSTextField? {
        if let textField = view as? NSTextField, textField.isEditable {
            return textField
        }
        for subview in view.subviews {
            if let found = findTextField(in: subview) {
                return found
            }
        }
        return nil
    }

    func dismiss() {
        window?.orderOut(nil)
        window = nil
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
    }
}

import AppKit

enum SoundPlayer {
    static var enabled = true

    static func playCompletion() {
        guard enabled else { return }
        NSSound(named: "Glass")?.play()
    }
}

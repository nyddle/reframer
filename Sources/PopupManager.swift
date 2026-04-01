import AppKit
import SwiftUI

/// Manages the floating result panel.
@MainActor
class PopupManager: ObservableObject {
    static let shared = PopupManager()

    enum State {
        case idle
        case loading(original: String)
        case result(original: String, result: String)
        case error(String)
    }

    @Published var state: State = .idle
    private var panel: NSPanel?

    func showLoading(originalText: String) {
        state = .loading(original: originalText)
        showPanel()
    }

    func showResult(original: String, result: String) {
        state = .result(original: original, result: result)
    }

    func showError(_ message: String) {
        state = .error(message)
        showPanel()
    }

    func accept() {
        if case .result(_, let result) = state {
            // Paste the result into the original app
            dismiss()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                TextService.replaceSelectedText(with: result)
            }
        }
    }

    func dismiss() {
        state = .idle
        panel?.orderOut(nil)
        panel = nil
    }

    private func showPanel() {
        if panel == nil {
            let view = PopupView()
                .environmentObject(self)

            let hostingView = NSHostingView(rootView: view)
            hostingView.frame = NSRect(x: 0, y: 0, width: 480, height: 320)

            let panel = NSPanel(
                contentRect: hostingView.frame,
                styleMask: [.titled, .closable, .fullSizeContentView, .nonactivatingPanel],
                backing: .buffered,
                defer: false
            )
            panel.contentView = hostingView
            panel.isFloatingPanel = true
            panel.level = .floating
            panel.titlebarAppearsTransparent = true
            panel.titleVisibility = .hidden
            panel.isMovableByWindowBackground = true
            panel.backgroundColor = .clear

            // Center on screen
            if let screen = NSScreen.main {
                let screenFrame = screen.visibleFrame
                let x = screenFrame.midX - hostingView.frame.width / 2
                let y = screenFrame.midY - hostingView.frame.height / 2
                panel.setFrameOrigin(NSPoint(x: x, y: y))
            }

            self.panel = panel
        }

        panel?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}

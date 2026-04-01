import AppKit

/// Orchestrates the grab → AI call → show result flow.
@MainActor
class ReframeController {
    static let shared = ReframeController()

    func reframeSelectedText() async {
        // 1. Grab selected text
        guard let selectedText = TextService.getSelectedText(), !selectedText.isEmpty else {
            PopupManager.shared.showError("No text selected. Select some text first, then press ⌘⇧R.")
            return
        }

        // 2. Show loading state
        PopupManager.shared.showLoading(originalText: selectedText)

        // 3. Call AI
        do {
            let result = try await AIService.reframe(text: selectedText, mode: Settings.shared.mode)
            PopupManager.shared.showResult(original: selectedText, result: result)
        } catch {
            PopupManager.shared.showError(error.localizedDescription)
        }
    }
}

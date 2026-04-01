import AppKit

/// Grabs and replaces selected text in any app via the Accessibility API.
enum TextService {

    /// Copy the currently selected text to a private pasteboard and return it.
    static func getSelectedText() -> String? {
        // Save current pasteboard contents
        let pasteboard = NSPasteboard.general
        let oldContents = pasteboard.pasteboardItems?.compactMap { item -> [NSPasteboard.PasteboardType: Data]? in
            var dict = [NSPasteboard.PasteboardType: Data]()
            for type in item.types {
                if let data = item.data(forType: type) {
                    dict[type] = data
                }
            }
            return dict.isEmpty ? nil : dict
        } ?? []

        // Clear and copy
        pasteboard.clearContents()
        simulateCopy()

        // Small delay for the copy to complete
        Thread.sleep(forTimeInterval: 0.1)

        let selectedText = pasteboard.string(forType: .string)

        // Restore old pasteboard contents
        pasteboard.clearContents()
        for itemDict in oldContents {
            let item = NSPasteboardItem()
            for (type, data) in itemDict {
                item.setData(data, forType: type)
            }
            pasteboard.writeObjects([item])
        }

        return selectedText
    }

    /// Replace the currently selected text by pasting new text.
    static func replaceSelectedText(with newText: String) {
        // Save current pasteboard
        let pasteboard = NSPasteboard.general
        let oldContents = pasteboard.pasteboardItems?.compactMap { item -> [NSPasteboard.PasteboardType: Data]? in
            var dict = [NSPasteboard.PasteboardType: Data]()
            for type in item.types {
                if let data = item.data(forType: type) {
                    dict[type] = data
                }
            }
            return dict.isEmpty ? nil : dict
        } ?? []

        // Set new text and paste
        pasteboard.clearContents()
        pasteboard.setString(newText, forType: .string)
        simulatePaste()

        Thread.sleep(forTimeInterval: 0.1)

        // Restore old pasteboard contents
        pasteboard.clearContents()
        for itemDict in oldContents {
            let item = NSPasteboardItem()
            for (type, data) in itemDict {
                item.setData(data, forType: type)
            }
            pasteboard.writeObjects([item])
        }
    }

    // MARK: - Private

    private static func simulateCopy() {
        simulateKeyPress(keyCode: 8, modifierFlags: .maskCommand) // ⌘C
    }

    private static func simulatePaste() {
        simulateKeyPress(keyCode: 9, modifierFlags: .maskCommand) // ⌘V
    }

    private static func simulateKeyPress(keyCode: CGKeyCode, modifierFlags: CGEventFlags) {
        let source = CGEventSource(stateID: .hidSystemState)
        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true)
        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false)
        keyDown?.flags = modifierFlags
        keyUp?.flags = modifierFlags
        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
    }
}

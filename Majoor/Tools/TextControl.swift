import AppKit
import ApplicationServices

/// Reads and writes text in whatever app has focus (Majoor's notch panel never
/// takes focus, so that's the app the user is working in).
///
/// - Reading the selection: Accessibility (`kAXSelectedTextAttribute`) first;
///   apps that don't expose it (Chrome pages, Electron) get a ⌘C round-trip.
/// - Writing: always paste (put text on the pasteboard, ⌘V, then put the
///   user's clipboard back). Setting text through Accessibility reports success
///   in many apps that then ignore it; paste works everywhere a person can type.
/// - Never reads a secure (password) field.
///
/// Uses the Accessibility permission Majoor already has for the ⌃⌥ hotkey.
@MainActor
enum TextControl {

    struct Focus {
        let appName: String?
        let bundleID: String?
        /// The focused element looks like somewhere text can go.
        let isEditable: Bool
        let isSecure: Bool
        /// Selected text read through Accessibility (nil = unknown, "" = none).
        let selectedText: String?
    }

    // MARK: - Focus

    static func focus() -> Focus {
        let front = NSWorkspace.shared.frontmostApplication
        let element = focusedElement(pid: front?.processIdentifier)
        let role = element.flatMap { string($0, kAXRoleAttribute) }
        let subrole = element.flatMap { string($0, kAXSubroleAttribute) }
        let secure = subrole == (kAXSecureTextFieldSubrole as String)

        var editable = false
        if let element {
            let textRoles: Set<String> = [kAXTextFieldRole as String, kAXTextAreaRole as String,
                                          kAXComboBoxRole as String, "AXSearchField"]
            if let role, textRoles.contains(role) { editable = true }
            var settable: DarwinBoolean = false
            if AXUIElementIsAttributeSettable(element, kAXSelectedTextRangeAttribute as CFString, &settable) == .success,
               settable.boolValue { editable = true }
            if AXUIElementIsAttributeSettable(element, kAXValueAttribute as CFString, &settable) == .success,
               settable.boolValue, role != (kAXSliderRole as String) { editable = true }
        }

        let selected = (element != nil && !secure) ? element.flatMap { string($0, kAXSelectedTextAttribute) } : nil
        return Focus(appName: front?.localizedName, bundleID: front?.bundleIdentifier,
                     isEditable: editable, isSecure: secure, selectedText: selected)
    }

    private static func focusedElement(pid: pid_t?) -> AXUIElement? {
        var value: CFTypeRef?
        if AXUIElementCopyAttributeValue(AXUIElementCreateSystemWide(),
                                         kAXFocusedUIElementAttribute as CFString, &value) == .success,
           let value, CFGetTypeID(value) == AXUIElementGetTypeID() {
            return (value as! AXUIElement)
        }
        // Some apps only answer when asked through their own app element.
        guard let pid else { return nil }
        value = nil
        if AXUIElementCopyAttributeValue(AXUIElementCreateApplication(pid),
                                         kAXFocusedUIElementAttribute as CFString, &value) == .success,
           let value, CFGetTypeID(value) == AXUIElementGetTypeID() {
            return (value as! AXUIElement)
        }
        return nil
    }

    private static func string(_ element: AXUIElement, _ attribute: String) -> String? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success else { return nil }
        return value as? String
    }

    // MARK: - Read the selection

    /// The selected text in the focused app, or nil if nothing is selected
    /// (or it's a password field).
    static func selectedText() async -> String? {
        let f = focus()
        if f.isSecure { return nil }
        if let text = f.selectedText, !text.isEmpty { return text }
        // Accessibility had nothing: ask the app to copy, read it, restore.
        return await copyRoundTrip()
    }

    private static func copyRoundTrip() async -> String? {
        let pb = NSPasteboard.general
        ClipboardController.shared.setSuspended(true)
        defer { ClipboardController.shared.setSuspended(false) }

        let saved = snapshot(pb)
        let before = pb.changeCount
        postKey(KeyCode.c, flags: .maskCommand)

        // Apps answer ⌘C within a few ms; give slow ones up to 0.4 s.
        var copied: String?
        for _ in 0..<20 {
            try? await Task.sleep(nanoseconds: 20_000_000)
            if pb.changeCount != before {
                copied = pb.string(forType: .string)
                break
            }
        }
        if pb.changeCount != before { restore(saved, to: pb) }
        guard let copied, !copied.isEmpty else { return nil }
        return copied
    }

    // MARK: - Insert

    enum InsertResult {
        /// Pasted into a field Accessibility confirmed as editable; clipboard restored.
        case inserted
        /// Pasted, but the focus couldn't be confirmed as a text field, so the
        /// text was left on the clipboard for a manual ⌘V.
        case pastedUnconfirmed
        /// Focus is a password field: nothing was typed.
        case refusedSecure
    }

    /// Type `text` at the cursor (replacing any selection) in the focused app.
    @discardableResult
    static func insert(_ text: String) async -> InsertResult {
        let f = focus()
        if f.isSecure { return .refusedSecure }

        let pb = NSPasteboard.general
        ClipboardController.shared.setSuspended(true)
        defer { ClipboardController.shared.setSuspended(false) }

        let saved = snapshot(pb)
        pb.clearContents()
        let item = NSPasteboardItem()
        item.setString(text, forType: .string)
        // Tell clipboard managers (ours included) this isn't a user copy.
        item.setString("", forType: NSPasteboard.PasteboardType("org.nspasteboard.TransientType"))
        item.setString("", forType: NSPasteboard.PasteboardType("org.nspasteboard.AutoGeneratedType"))
        pb.writeObjects([item])

        postKey(KeyCode.v, flags: .maskCommand)

        guard f.isEditable else {
            // Unknown target: keep the text on the clipboard as a safety net.
            Log.info("TextControl: focus not confirmed editable in \(f.appName ?? "?"); left text on the clipboard.")
            return .pastedUnconfirmed
        }
        // The target reads the pasteboard when it handles ⌘V; wait before
        // putting the user's clipboard back.
        try? await Task.sleep(nanoseconds: 250_000_000)
        restore(saved, to: pb)
        return .inserted
    }

    // MARK: - Keys

    private enum KeyCode {
        static let c: CGKeyCode = 8
        static let v: CGKeyCode = 9
    }

    private static func postKey(_ key: CGKeyCode, flags: CGEventFlags) {
        let source = CGEventSource(stateID: .combinedSessionState)
        // Flags are set explicitly, so a modifier the user is still holding
        // (⌃⌥ from the hotkey) doesn't turn ⌘V into ⌃⌥⌘V.
        let down = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: true)
        let up = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: false)
        down?.flags = flags
        up?.flags = flags
        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
    }

    // MARK: - Pasteboard snapshot

    private typealias Snapshot = [[(NSPasteboard.PasteboardType, Data)]]

    private static func snapshot(_ pb: NSPasteboard) -> Snapshot {
        (pb.pasteboardItems ?? []).map { item in
            item.types.compactMap { type in item.data(forType: type).map { (type, $0) } }
        }
    }

    private static func restore(_ saved: Snapshot, to pb: NSPasteboard) {
        pb.clearContents()
        guard !saved.isEmpty else { return }
        let items: [NSPasteboardItem] = saved.map { pairs in
            let item = NSPasteboardItem()
            for (type, data) in pairs { item.setData(data, forType: type) }
            return item
        }
        pb.writeObjects(items)
    }
}

/// What a key press in the panel means. Pure, so the decision is tested without AppKit; the app
/// passes in the event's key code, whether ⌘ or ⌃ alone is held, and its characters.
public enum PanelKey: Equatable, Sendable {
    case moveDown, moveUp, acceptCompletion
    /// Esc with text in the field.
    case clear
    /// Esc on an empty field.
    case close
    case activate(reveal: Bool)
    /// ⌘C: copies a sum's result, otherwise left to the field.
    case copy
    /// ⌘1–⌘5 on an empty field.
    case openRecent(Int)
    /// ⌘, opens Settings and ⌘Q quits, since the menu bar icon that also offers them can be off.
    case settings, quit
    /// Not ours: the field gets it.
    case pass

    public static func decide(keyCode: Int, commandOnly: Bool, controlOnly: Bool = false,
                              characters: String?, queryIsEmpty: Bool) -> PanelKey {
        switch keyCode {
        case 125: return .moveDown
        case 126: return .moveUp
        case 48: return .acceptCompletion
        // Whatever modifiers are still held: pressing Esc while ⌘ from ⌘Space is still down
        // arrives as ⌘Esc and must close all the same.
        case 53: return queryIsEmpty ? .close : .clear
        case 36, 76: return .activate(reveal: commandOnly)
        default: break
        }
        // By character, not key code, so the letters follow the keyboard layout as AppKit's own
        // ⌃ and ⌘ bindings do. Lowercased, since Caps Lock uppercases them.
        guard let key = characters?.lowercased() else { return .pass }
        // ⌃J/⌃K move like vim, ⌃N/⌃P like Emacs. ⌃K would otherwise kill to the end of the line.
        if controlOnly {
            switch key {
            case "j", "n": return .moveDown
            case "k", "p": return .moveUp
            default: return .pass
            }
        }
        guard commandOnly else { return .pass }
        if key == "c" { return .copy }
        if key == "," { return .settings }
        if key == "q" { return .quit }
        if queryIsEmpty, let n = Int(key), (1...5).contains(n) { return .openRecent(n) }
        return .pass
    }
}

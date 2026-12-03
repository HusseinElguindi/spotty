import SwiftUI

@main
struct SpottyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    /// Settings' "Show in menu bar". Without it, ⌘, and ⌘Q in the panel, or opening Spotty again,
    /// reach Settings and Quit.
    @AppStorage(MenuBarIcon.key) private var showsIcon = true

    var body: some Scene {
        MenuBarExtra("Spotty", systemImage: "magnifyingglass", isInserted: $showsIcon) {
            MenuContent(delegate: delegate)
        }
    }
}

enum MenuBarIcon {
    static let key = "showMenuBarIcon"
}

private struct MenuContent: View {
    let delegate: AppDelegate

    var body: some View {
        Button("Open Spotty") { delegate.showPanel() }
        if delegate.hotKey?.isRegistered == false {
            Text("⌘Space is taken by another app")
        }
        Divider()
        Button("Settings…") { delegate.showSettings() }
            .keyboardShortcut(",")
        Button("Quit Spotty") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}

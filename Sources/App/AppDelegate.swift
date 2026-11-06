import AppKit

/// Receives documents opened from Finder, the Dock, or `open -a ReadmeLens`.
///
/// SwiftUI's `WindowGroup` has no hook for this on macOS, so the classic
/// AppKit callback is bridged to the shared document model.
final class AppDelegate: NSObject, NSApplicationDelegate {

    /// Set by the app at launch.
    @MainActor static var document: DocumentModel?

    /// Files handed over before the model existed.
    @MainActor private static var queued: [URL] = []

    /// Finder may deliver a multi-file selection as several separate open
    /// events rather than one. The first event opens straight away, so the
    /// document appears with no delay, and any batch arriving soon after it
    /// is treated as part of the same selection: it extends the trail rather
    /// than replacing it.
    private static let continuationWindow: TimeInterval = 3
    @MainActor private static var lastOpenedAt: Date?

    /// Set once AppKit has finished launching. Documents a launch was asked
    /// to open are delivered before this, so once it is set the window knows
    /// whether it has a real file to show or should fall back to the welcome
    /// document.
    @MainActor private static var hasFinishedLaunching = false
    @MainActor private static var launchWaiters: [CheckedContinuation<Void, Never>] = []
    /// Extra time after launch for an open event that lands just behind it.
    private static let launchGrace: UInt64 = 150_000_000

    /// Invoked for File ▸ Print. AppKit sends `print:` down the responder
    /// chain; if nothing implements it, macOS shows its own "does not support
    /// printing" alert, which is what happens if this is left to SwiftUI's
    /// command placements alone.
    @MainActor static var printHandler: (() -> Void)?

    func application(_ application: NSApplication, open urls: [URL]) {
        let files = urls.filter { !$0.hasDirectoryPath }
        guard !files.isEmpty else { return }
        Task { @MainActor in Self.enqueue(files) }
    }

    /// Opens files the moment they arrive, extending the current trail when
    /// they belong to the same selection as the previous batch.
    @MainActor
    private static func enqueue(_ files: [URL]) {
        guard let document else {
            queued.append(contentsOf: files)
            return
        }

        let isContinuation = lastOpenedAt.map {
            Date().timeIntervalSince($0) < continuationWindow
        } ?? false

        if isContinuation {
            document.append(files)
        } else {
            document.open(files)
        }
        lastOpenedAt = Date()
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        Task { @MainActor in Self.finishLaunching() }
    }

    @MainActor
    private static func finishLaunching() {
        hasFinishedLaunching = true
        let waiters = launchWaiters
        launchWaiters.removeAll()
        waiters.forEach { $0.resume() }
    }

    /// Returns once any documents the launch was asked to open have had the
    /// chance to arrive. The window waits on this before showing the welcome
    /// document, so a file opened from Finder or `open -a` is the first thing
    /// on screen instead of appearing after the welcome page.
    @MainActor
    static func settleLaunch() async {
        if !hasFinishedLaunching {
            await withCheckedContinuation { launchWaiters.append($0) }
        }
        try? await Task.sleep(nanoseconds: launchGrace)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    /// Right- (or Control-) clicking the Dock icon: recently opened documents,
    /// newest first, backed by the same list `noteNewRecentDocumentURL` feeds
    /// for File ▸ Open Recent.
    @MainActor
    func applicationDockMenu(_ sender: NSApplication) -> NSMenu? {
        let recents = NSDocumentController.shared.recentDocumentURLs
            .filter { FileManager.default.fileExists(atPath: $0.path) }
        guard !recents.isEmpty else { return nil }

        let menu = NSMenu()
        for url in recents {
            let item = NSMenuItem(
                title: url.lastPathComponent,
                action: #selector(openRecentDocument(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = url
            item.image = NSWorkspace.shared.icon(forFile: url.path)
            menu.addItem(item)
        }
        return menu
    }

    @MainActor
    @objc private func openRecentDocument(_ sender: NSMenuItem) {
        guard let url = sender.representedObject as? URL else { return }
        Self.document?.open(url)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc(print:)
    func printDocument(_ sender: Any?) {
        Task { @MainActor in Self.printHandler?() }
    }



    /// Called once the model is ready, to drain anything Finder sent early.
    @MainActor
    static func attach(_ model: DocumentModel) {
        document = model
        if !queued.isEmpty {
            let pending = queued
            queued.removeAll()
            model.open(pending)
            lastOpenedAt = Date()
            return
        }
        let arguments = launchArgumentURLs()
        if !arguments.isEmpty {
            model.open(arguments)
            lastOpenedAt = Date()
        }
    }

    /// Supports `ReadmeLens.app/Contents/MacOS/ReadmeLens a.md b.md`, which is
    /// how the app is driven from a terminal.
    @MainActor
    private static func launchArgumentURLs() -> [URL] {
        CommandLine.arguments.dropFirst().compactMap { argument in
            guard !argument.hasPrefix("-") else { return nil }
            let url = URL(fileURLWithPath: argument).standardizedFileURL
            return FileManager.default.fileExists(atPath: url.path) ? url : nil
        }
    }
}

/// Keeps File ▸ Print enabled: AppKit validates the item before showing it,
/// and an unvalidated action renders the menu entry grey.
extension AppDelegate: NSMenuItemValidation {
    func validateMenuItem(_ item: NSMenuItem) -> Bool {
        guard item.action == #selector(printDocument(_:)) else { return true }
        return MainActor.assumeIsolated { Self.printHandler != nil }
    }
}

#if os(macOS)
import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// "Open in <editor>" plus an "Open With" submenu, for image context menus.
/// The editor is the one chosen in Settings (`AppState.imageEditorURL`).
struct OpenWithMenuItems: View {
    @Environment(AppState.self) private var appState
    let fileURLs: [URL]

    var body: some View {
        if let first = fileURLs.first {
            if let editor = appState.imageEditorURL,
               FileManager.default.fileExists(atPath: editor.path) {
                Button {
                    AppLauncher.open(fileURLs, with: editor, appState: appState)
                } label: {
                    Label("Open in \(AppLauncher.displayName(of: editor))", systemImage: "paintbrush")
                }
            }

            Menu {
                ForEach(AppLauncher.applications(toOpen: first), id: \.self) { app in
                    Button {
                        AppLauncher.open(fileURLs, with: app, appState: appState)
                    } label: {
                        Label {
                            Text(AppLauncher.displayName(of: app))
                        } icon: {
                            Image(nsImage: AppLauncher.icon(of: app))
                        }
                    }
                }
                Divider()
                Button("Other…") {
                    if let app = AppLauncher.chooseApplication() {
                        AppLauncher.open(fileURLs, with: app, appState: appState)
                    }
                }
            } label: {
                Label("Open With", systemImage: "arrow.up.forward.app")
            }
        }
    }
}

@MainActor
enum AppLauncher {
    /// Context menus can be built for every row in a grid, and nearly every
    /// result is a PNG, so cache the LaunchServices lookup per file extension.
    private static var appsByExtension: [String: [URL]] = [:]

    static func applications(toOpen fileURL: URL) -> [URL] {
        let ext = fileURL.pathExtension.lowercased()
        if let cached = appsByExtension[ext] { return cached }
        let apps = NSWorkspace.shared.urlsForApplications(toOpen: fileURL)
            .sorted { displayName(of: $0).localizedStandardCompare(displayName(of: $1)) == .orderedAscending }
        appsByExtension[ext] = apps
        return apps
    }

    static func displayName(of appURL: URL) -> String {
        FileManager.default.displayName(atPath: appURL.path)
            .replacingOccurrences(of: ".app", with: "")
    }

    static func icon(of appURL: URL) -> NSImage {
        let image = NSWorkspace.shared.icon(forFile: appURL.path)
        image.size = NSSize(width: 16, height: 16)
        return image
    }

    static func chooseApplication(title: String = "Choose Application") -> URL? {
        let panel = NSOpenPanel()
        panel.title = title
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedContentTypes = [.applicationBundle]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        return panel.runModal() == .OK ? panel.url : nil
    }

    static func open(_ fileURLs: [URL], with appURL: URL, appState: AppState) {
        NSWorkspace.shared.open(fileURLs, withApplicationAt: appURL,
                                configuration: NSWorkspace.OpenConfiguration()) { _, error in
            guard let error else { return }
            Task { @MainActor in
                appState.showToast("Could not open in \(displayName(of: appURL)): \(error.localizedDescription)",
                                   icon: "xmark.circle", style: .error)
            }
        }
    }
}
#endif

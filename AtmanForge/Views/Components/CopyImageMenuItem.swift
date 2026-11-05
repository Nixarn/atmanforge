#if os(macOS)
import AppKit
import SwiftUI

/// "Copy" for image context menus: puts the image(s) on the pasteboard so they
/// paste into other apps as pictures, and into Finder as files when backed by one.
struct CopyImageMenuItem: View {
    let fileURLs: [URL]
    var imageData: [Data] = []

    var body: some View {
        let count = max(fileURLs.count, imageData.count)
        Button {
            if fileURLs.isEmpty {
                ImagePasteboard.copy(imageData: imageData)
            } else {
                ImagePasteboard.copy(fileURLs: fileURLs)
            }
        } label: {
            Label(count > 1 ? "Copy \(count) Images" : "Copy", systemImage: "doc.on.doc")
        }
        .disabled(count == 0)
    }
}

enum ImagePasteboard {
    static func copy(fileURLs: [URL]) {
        let items: [NSPasteboardItem] = fileURLs.compactMap { url in
            guard let image = NSImage(contentsOf: url) else { return nil }
            let item = NSPasteboardItem()
            if let tiff = image.tiffRepresentation {
                item.setData(tiff, forType: .tiff)
            }
            item.setString(url.absoluteString, forType: .fileURL)
            return item
        }
        write(items)
    }

    static func copy(imageData: [Data]) {
        let items: [NSPasteboardItem] = imageData.compactMap { data in
            guard let tiff = NSImage(data: data)?.tiffRepresentation else { return nil }
            let item = NSPasteboardItem()
            item.setData(tiff, forType: .tiff)
            return item
        }
        write(items)
    }

    private static func write(_ items: [NSPasteboardItem]) {
        guard !items.isEmpty else { return }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.writeObjects(items)
    }
}
#endif

import SwiftUI
import AppKit

struct AppConstants {
    static let fontSize: CGFloat = 12
    static let font = NSFont(name: "Monaco", size: fontSize) ?? NSFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
    static let sidebarInitialWidth: CGFloat = 200
    static let sidebarMinWidth: CGFloat = 150
    static let sidebarMaxWidth: CGFloat = 400
    static let hoverDeleteColor = NSColor.gray.withAlphaComponent(0.5)
    static let selectedFileColor = NSColor.controlAccentColor
    static let recentFilesKey = "RecentFiles"
}


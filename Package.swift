// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "EvansNotesApp",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(
            name: "EvansNotesApp",
            targets: ["EvansNotesApp"]
        )
    ],
    targets: [
        .executableTarget(
            name: "EvansNotesApp",
            path: "EvansNotesApp",
            sources: [
                "EvansNotesApp.swift",
                "ContentView.swift",
                "AppConstants.swift",
                "DocumentManager.swift",
                "SidebarView.swift",
                "EditorView.swift"
            ]
        )
    ]
)


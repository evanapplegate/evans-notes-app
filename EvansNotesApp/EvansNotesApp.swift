import SwiftUI

@main
struct EvansNotesApp: App {
    @StateObject private var documentManager = DocumentManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(documentManager)
                .frame(minWidth: 800, minHeight: 600)
        }
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(replacing: .saveItem) {}
            CommandMenu("File") {
                Button("Open...") {
                    documentManager.openFile()
                }
                .keyboardShortcut("o", modifiers: .command)
                
                Button("Save") {
                    documentManager.saveCurrentFile()
                }
                .keyboardShortcut("s", modifiers: .command)
                
                Button("Save As...") {
                    documentManager.saveAsCurrentFile()
                }
                .keyboardShortcut("s", modifiers: [.command, .shift])
            }
            CommandMenu("Format") {
                Button("Bold") {
                    documentManager.toggleBold()
                }
                .keyboardShortcut("b", modifiers: .command)
                
                Button("Italic") {
                    documentManager.toggleItalic()
                }
                .keyboardShortcut("i", modifiers: .command)
                
                Button("Underline") {
                    documentManager.toggleUnderline()
                }
                .keyboardShortcut("u", modifiers: .command)
            }
            CommandMenu("View") {
                Button("Zoom In") {
                    documentManager.zoomIn()
                }
                .keyboardShortcut("=", modifiers: .command)
                
                Button("Zoom Out") {
                    documentManager.zoomOut()
                }
                .keyboardShortcut("-", modifiers: .command)
            }
        }
    }
}


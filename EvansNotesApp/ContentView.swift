import SwiftUI

struct ContentView: View {
    @EnvironmentObject var documentManager: DocumentManager
    @State private var sidebarWidth: CGFloat = AppConstants.sidebarInitialWidth
    
    var body: some View {
        HSplitView {
            SidebarView()
                .frame(minWidth: AppConstants.sidebarMinWidth, maxWidth: AppConstants.sidebarMaxWidth)
            
            EditorView()
                .frame(minWidth: 400)
        }
        .frame(minWidth: 800, minHeight: 600)
        .onAppear {
            updateWindowTitle()
        }
        .onChange(of: documentManager.currentFile) { _ in
            updateWindowTitle()
        }
    }
    
    private func updateWindowTitle() {
        if let window = NSApplication.shared.windows.first {
            if let file = documentManager.currentFile {
                window.title = file.lastPathComponent
            } else {
                window.title = "Untitled"
            }
        }
    }
}


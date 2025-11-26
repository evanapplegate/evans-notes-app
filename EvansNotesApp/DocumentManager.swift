import SwiftUI
import AppKit

class DocumentManager: ObservableObject {
    @Published var recentFiles: [URL] = []
    @Published var currentFile: URL?
    @Published var currentContent: String = ""
    @Published var hasUnsavedChanges: Bool = false
    @Published var selectedFileIndex: Int?
    
    private var textView: NSTextView?
    private var currentZoom: CGFloat = 1.0
    
    init() {
        loadRecentFiles()
    }
    
    func setTextView(_ textView: NSTextView) {
        self.textView = textView
    }
    
    private var downloadsDirectory: URL? {
        FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first
    }
    
    func openFile() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        if let downloads = downloadsDirectory {
            panel.directoryURL = downloads
        }
        UserDefaults.standard.set(true, forKey: "NSNavPanelExpandedStateForOpenMode")
        
        if panel.runModal() == .OK {
            guard let url = panel.url else { return }
            loadFile(url: url)
        }
    }
    
    func loadFile(url: URL) {
        if hasUnsavedChanges {
            // Handle unsaved changes - for now just load
        }
        
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            currentFile = url
            currentContent = content
            hasUnsavedChanges = false
            
            if let index = recentFiles.firstIndex(of: url) {
                recentFiles.remove(at: index)
            }
            recentFiles.insert(url, at: 0)
            selectedFileIndex = 0
            
            saveRecentFiles()
            updateTextView()
        } catch {
            print("Error loading file: \(error)")
        }
    }
    
    func createNewNote() {
        if hasUnsavedChanges {
            // Handle unsaved changes
        }
        
        currentFile = nil
        currentContent = ""
        hasUnsavedChanges = false
        selectedFileIndex = nil
        updateTextView()
    }
    
    func saveCurrentFile() {
        guard let file = currentFile else {
            saveAsCurrentFile()
            return
        }
        
        saveToFile(url: file)
    }
    
    func saveAsCurrentFile() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.plainText]
        panel.canCreateDirectories = true
        if let downloads = downloadsDirectory {
            panel.directoryURL = downloads
        }
        UserDefaults.standard.set(true, forKey: "NSNavPanelExpandedStateForSaveMode")
        
        if panel.runModal() == .OK {
            guard let url = panel.url else { return }
            saveToFile(url: url)
            if !recentFiles.contains(url) {
                recentFiles.insert(url, at: 0)
                saveRecentFiles()
            }
        }
    }
    
    private func saveToFile(url: URL) {
        do {
            try currentContent.write(to: url, atomically: true, encoding: .utf8)
            currentFile = url
            hasUnsavedChanges = false
        } catch {
            print("Error saving file: \(error)")
        }
    }
    
    func closeFile(at index: Int) {
        guard index < recentFiles.count else { return }
        
        let url = recentFiles[index]
        
        if url == currentFile {
            createNewNote()
        }
        
        recentFiles.remove(at: index)
        saveRecentFiles()
        
        if selectedFileIndex == index {
            selectedFileIndex = nil
        } else if let selected = selectedFileIndex, selected > index {
            selectedFileIndex = selected - 1
        }
    }
    
    func selectFile(at index: Int) {
        guard index < recentFiles.count else { return }
        selectedFileIndex = index
        loadFile(url: recentFiles[index])
    }
    
    func updateContent(_ content: String) {
        currentContent = content
        hasUnsavedChanges = true
    }
    
    private func updateTextView() {
        guard let textView = textView else { return }
        if textView.string != currentContent {
            let selectedRange = textView.selectedRange()
            textView.string = currentContent
            if selectedRange.location <= currentContent.count {
                textView.setSelectedRange(selectedRange)
            }
        }
    }
    
    func toggleBold() {
        toggleFontTrait(.boldFontMask)
    }
    
    func toggleItalic() {
        toggleFontTrait(.italicFontMask)
    }
    
    func toggleUnderline() {
        guard let textView = textView else { return }
        let range = textView.selectedRange()
        
        if range.length > 0, let storage = textView.textStorage {
            storage.beginEditing()
            storage.enumerateAttribute(.underlineStyle, in: range, options: []) { value, subRange, _ in
                if let underlineStyle = value as? Int, underlineStyle != 0 {
                    storage.removeAttribute(.underlineStyle, range: subRange)
                } else {
                    storage.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: subRange)
                }
            }
            storage.endEditing()
        } else {
            let currentStyle = textView.typingAttributes[.underlineStyle] as? Int ?? 0
            if currentStyle != 0 {
                textView.typingAttributes.removeValue(forKey: .underlineStyle)
            } else {
                textView.typingAttributes[.underlineStyle] = NSUnderlineStyle.single.rawValue
            }
        }
    }

    private func toggleFontTrait(_ trait: NSFontTraitMask) {
        guard let textView = textView else { return }
        let fontManager = NSFontManager.shared
        let range = textView.selectedRange()
        let baseSize = AppConstants.fontSize * currentZoom
        let defaultFont = NSFont(name: "Menlo", size: baseSize) ?? NSFont.monospacedSystemFont(ofSize: baseSize, weight: .regular)
        
        if range.length > 0, let storage = textView.textStorage {
            storage.beginEditing()
            storage.enumerateAttribute(.font, in: range, options: []) { value, subRange, _ in
                let currentFont = (value as? NSFont) ?? defaultFont
                let traits = fontManager.traits(of: currentFont)
                let newFont: NSFont
                if traits.contains(trait) {
                    newFont = fontManager.convert(currentFont, toNotHaveTrait: trait)
                } else {
                    newFont = fontManager.convert(currentFont, toHaveTrait: trait)
                }
                storage.addAttribute(.font, value: newFont, range: subRange)
            }
            storage.endEditing()
        } else {
            var attributes = textView.typingAttributes
            let currentFont = (attributes[.font] as? NSFont) ?? textView.font ?? defaultFont
            let traits = fontManager.traits(of: currentFont)
            let newFont: NSFont
            if traits.contains(trait) {
                newFont = fontManager.convert(currentFont, toNotHaveTrait: trait)
            } else {
                newFont = fontManager.convert(currentFont, toHaveTrait: trait)
            }
            attributes[.font] = newFont
            textView.typingAttributes = attributes
            textView.font = newFont
        }
    }
    
    func zoomIn() {
        currentZoom = min(currentZoom + 0.1, 3.0)
        applyZoom()
    }
    
    func zoomOut() {
        currentZoom = max(currentZoom - 0.1, 0.5)
        applyZoom()
    }
    
    private func applyZoom() {
        let newSize = AppConstants.fontSize * currentZoom
        let font = NSFont(name: "Menlo", size: newSize) ?? NSFont.monospacedSystemFont(ofSize: newSize, weight: .regular)
        textView?.font = font
    }
    
    private func loadRecentFiles() {
        if let data = UserDefaults.standard.data(forKey: AppConstants.recentFilesKey),
           let urls = URL.decode(from: data) {
            recentFiles = urls.filter { FileManager.default.fileExists(atPath: $0.path) }
        }
    }
    
    private func saveRecentFiles() {
        if let data = URL.encode(recentFiles) {
            UserDefaults.standard.set(data, forKey: AppConstants.recentFilesKey)
        }
    }
}

// URL already conforms to Codable in Foundation, but we need custom encoding for UserDefaults
extension URL {
    static func decode(from data: Data) -> [URL]? {
        if let strings = try? JSONDecoder().decode([String].self, from: data) {
            return strings.compactMap { URL(fileURLWithPath: $0) }
        }
        return nil
    }
    
    static func encode(_ urls: [URL]) -> Data? {
        let strings = urls.map { $0.path }
        return try? JSONEncoder().encode(strings)
    }
}


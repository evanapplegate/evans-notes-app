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
    
    func openFile() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        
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
        guard let textView = textView else { return }
        let range = textView.selectedRange()
        let baseSize = AppConstants.fontSize * currentZoom
        
        if range.length > 0 {
            let attributedString = NSMutableAttributedString(attributedString: textView.textStorage!)
            attributedString.enumerateAttribute(.font, in: range, options: []) { value, range, _ in
                if let font = value as? NSFont {
                    let traits = font.fontDescriptor.symbolicTraits
                    let baseFont = NSFont(name: "Monaco", size: baseSize) ?? NSFont.monospacedSystemFont(ofSize: baseSize, weight: .regular)
                    if traits.contains(.bold) {
                        attributedString.addAttribute(.font, value: baseFont, range: range)
                    } else {
                        let boldFont = NSFontManager.shared.convert(baseFont, toHaveTrait: .boldFontMask)
                        attributedString.addAttribute(.font, value: boldFont, range: range)
                    }
                } else {
                    let baseFont = NSFont(name: "Monaco", size: baseSize) ?? NSFont.monospacedSystemFont(ofSize: baseSize, weight: .regular)
                    let boldFont = NSFontManager.shared.convert(baseFont, toHaveTrait: .boldFontMask)
                    attributedString.addAttribute(.font, value: boldFont, range: range)
                }
            }
            textView.textStorage?.setAttributedString(attributedString)
        } else {
            let currentFont = textView.font ?? AppConstants.font
            let traits = currentFont.fontDescriptor.symbolicTraits
            if traits.contains(.bold) {
                textView.font = NSFont(name: "Monaco", size: baseSize) ?? NSFont.monospacedSystemFont(ofSize: baseSize, weight: .regular)
            } else {
                let font = NSFont(name: "Monaco", size: baseSize) ?? NSFont.monospacedSystemFont(ofSize: baseSize, weight: .regular)
                textView.font = NSFontManager.shared.convert(font, toHaveTrait: .boldFontMask)
            }
        }
    }
    
    func toggleItalic() {
        guard let textView = textView else { return }
        let range = textView.selectedRange()
        let baseSize = AppConstants.fontSize * currentZoom
        
        if range.length > 0 {
            let attributedString = NSMutableAttributedString(attributedString: textView.textStorage!)
            attributedString.enumerateAttribute(.font, in: range, options: []) { value, range, _ in
                if let font = value as? NSFont {
                    let traits = font.fontDescriptor.symbolicTraits
                    let isBold = traits.contains(.bold)
                    let weight: NSFont.Weight = isBold ? .bold : .regular
                    
                    if traits.contains(.italic) {
                        let newFont = NSFont(name: "Monaco", size: baseSize) ?? NSFont.monospacedSystemFont(ofSize: baseSize, weight: weight)
                        attributedString.addAttribute(.font, value: newFont, range: range)
                        attributedString.removeAttribute(.obliqueness, range: range)
                    } else {
                        let newFont = NSFont(name: "Monaco", size: baseSize) ?? NSFont.monospacedSystemFont(ofSize: baseSize, weight: weight)
                        attributedString.addAttribute(.font, value: newFont, range: range)
                        attributedString.addAttribute(.obliqueness, value: 0.2, range: range)
                    }
                } else {
                    let newFont = NSFont(name: "Monaco", size: baseSize) ?? NSFont.monospacedSystemFont(ofSize: baseSize, weight: .regular)
                    attributedString.addAttribute(.font, value: newFont, range: range)
                    attributedString.addAttribute(.obliqueness, value: 0.2, range: range)
                }
            }
            textView.textStorage?.setAttributedString(attributedString)
        } else {
            let currentFont = textView.font ?? AppConstants.font
            let traits = currentFont.fontDescriptor.symbolicTraits
            let isBold = traits.contains(.bold)
            let weight: NSFont.Weight = isBold ? .bold : .regular
            
            let font = NSFont(name: "Monaco", size: baseSize) ?? NSFont.monospacedSystemFont(ofSize: baseSize, weight: weight)
            if isBold {
                textView.font = NSFontManager.shared.convert(font, toHaveTrait: .boldFontMask)
            } else {
                textView.font = font
            }
            
            let typingAttributes = textView.typingAttributes
            if let obliqueness = typingAttributes[.obliqueness] as? CGFloat, obliqueness > 0 {
                textView.typingAttributes.removeValue(forKey: .obliqueness)
            } else {
                textView.typingAttributes[.obliqueness] = 0.2
            }
        }
    }
    
    func toggleUnderline() {
        guard let textView = textView else { return }
        let range = textView.selectedRange()
        
        if range.length > 0 {
            let attributedString = NSMutableAttributedString(attributedString: textView.textStorage!)
            attributedString.enumerateAttribute(.underlineStyle, in: range, options: []) { value, range, _ in
                if let underlineStyle = value as? Int, underlineStyle != 0 {
                    attributedString.removeAttribute(.underlineStyle, range: range)
                } else {
                    attributedString.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: range)
                }
            }
            textView.textStorage?.setAttributedString(attributedString)
        } else {
            let currentStyle = textView.typingAttributes[.underlineStyle] as? Int ?? 0
            if currentStyle != 0 {
                textView.typingAttributes.removeValue(forKey: .underlineStyle)
            } else {
                textView.typingAttributes[.underlineStyle] = NSUnderlineStyle.single.rawValue
            }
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
        let font = NSFont(name: "Monaco", size: newSize) ?? NSFont.monospacedSystemFont(ofSize: newSize, weight: .regular)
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


import SwiftUI
import AppKit

final class PlainTextView: NSTextView {
    override var acceptsFirstResponder: Bool { true }
    
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        window?.makeFirstResponder(self)
    }
}

struct EditorView: NSViewRepresentable {
    @EnvironmentObject var documentManager: DocumentManager
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        let textView = PlainTextView()
        
        textView.font = AppConstants.font
        textView.isEditable = true
        textView.isSelectable = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.smartInsertDeleteEnabled = false
        textView.allowsUndo = true
        textView.isRichText = true
        textView.importsGraphics = false
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.minSize = NSSize(width: 0, height: scrollView.contentSize.height)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.autoresizingMask = [.width]
        textView.usesRuler = false
        textView.usesInspectorBar = false
        textView.usesFontPanel = false
        textView.typingAttributes = [.font: AppConstants.font]
        
        // Configure text container
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(width: scrollView.contentSize.width, height: CGFloat.greatestFiniteMagnitude)
        
        // Calculate baseline offset to align with sidebar
        let sidebarFont = NSFont.systemFont(ofSize: 13)
        let sidebarBaseline = sidebarFont.ascender
        let editorBaseline = AppConstants.font.ascender
        let baselineOffset = sidebarBaseline - editorBaseline
        
        textView.textContainerInset = NSSize(width: 12, height: max(8, baselineOffset))
        textView.drawsBackground = true
        textView.backgroundColor = NSColor.textBackgroundColor
        
        scrollView.documentView = textView
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        
        documentManager.setTextView(textView)
        
        // Set initial content
        textView.string = documentManager.currentContent
        textView.typingAttributes = [.font: AppConstants.font]
        
        context.coordinator.textView = textView
        
        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.textDidChange(_:)),
            name: NSText.didChangeNotification,
            object: textView
        )
        
        return scrollView
    }
    
    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? NSTextView else { return }
        
        let newContent = documentManager.currentContent
        if textView.string != newContent {
            let selectedRange = textView.selectedRange()
            textView.string = newContent
            if selectedRange.location <= newContent.count {
                textView.setSelectedRange(selectedRange)
            }
        }
    }
    
    class Coordinator: NSObject {
        var parent: EditorView
        var textView: NSTextView?
        
        init(_ parent: EditorView) {
            self.parent = parent
        }
        
        @objc func textDidChange(_ notification: Notification) {
            guard let textView = textView else { return }
            parent.documentManager.updateContent(textView.string)
        }
    }
}


# Evan's Notes App - Implementation Plan

## Project Structure

Create a standard macOS SwiftUI app with:
- `EvansNotesApp.swift` - Main app entry point
- `ContentView.swift` - Main window with split view
- `SidebarView.swift` - Recent files sidebar with hover-to-delete
- `EditorView.swift` - Text editor with monospace font
- `DocumentManager.swift` - Handles file operations and recent files persistence
- `AppDelegate.swift` - Keyboard shortcuts and menu handling
- `Info.plist` - App configuration
- Icon conversion from `icon.png` to `.icns`

## Key Components

### 1. Main Window (`ContentView.swift`)
- SwiftUI `HSplitView` with resizable divider between sidebar (left) and editor (right)
- Sidebar width ~25% of window initially, user can drag divider to resize
- Editor fills remaining space

### 2. Sidebar (`SidebarView.swift`)
- List of recent files + "New Note" option
- Click file → bold selection → load content in editor
- Hover over filename → show dim grey X button
- Click X → close file (remove from sidebar if not saved, or just close if saved)
- Persist recent files list using `UserDefaults` or `Codable` + file storage

### 3. Text Editor (`EditorView.swift`)
- `NSTextView` wrapped in SwiftUI using `NSViewRepresentable`
- Monospace font, size 12 (`NSFont.monospacedSystemFont(ofSize: 12, weight: .regular)`)
- Plain text editing (no rich text formatting UI, but support bold/italic/underline via shortcuts)
- Text container inset/padding adjusted so first line baseline aligns with top sidebar filename baseline for visual alignment

### 4. Document Manager (`DocumentManager.swift`)
- Track recent files (file paths + last accessed timestamps)
- Load/save file operations
- Handle "New Note" creation
- Persist recent files list to UserDefaults

### 5. Keyboard Shortcuts (`AppDelegate.swift` or menu handlers)
- Cmd+O: Open file
- Cmd+S: Save file
- Cmd+Shift+S: Save As
- Cmd+= / Cmd++: Zoom in
- Cmd+-: Zoom out
- Cmd+B: Bold
- Cmd+I: Italic
- Cmd+U: Underline

### 6. Icon Conversion
- Convert `icon.png` to `.icns` format using `iconutil` command
- Create `.iconset` directory structure with required sizes
- Update `Info.plist` to reference the icon

## Implementation Details

- Use SwiftUI for main UI structure
- Use AppKit (`NSTextView`) for text editing to get precise font control
- Store recent files as array of file URLs in UserDefaults
- Window title updates based on current file name
- Handle unsaved changes before closing files

## Code Quality & Architecture

### DRY Principles
- Extract shared constants (font size, colors, spacing) into `AppConstants.swift`
- Reusable view modifiers for common styling (hover effects, button styles)
- Single source of truth for document state via `DocumentManager` observable object
- Centralized keyboard shortcut handling in one location

### Modularity
- Clear separation: `DocumentManager` (data), `SidebarView` (UI), `EditorView` (UI), `ContentView` (composition)
- `DocumentManager` as `ObservableObject` for state management, injected via `@StateObject`/`@ObservedObject`
- Text editor wrapper isolated in `EditorView` with minimal coupling
- File operations abstracted behind `DocumentManager` protocol/class interface

### Maintainability
- Each file has single responsibility
- Type-safe file URL handling using `URL` instead of strings
- Error handling with clear, descriptive messages
- Consistent naming conventions (Swift naming guidelines)
- Comments only where logic is non-obvious
- No magic numbers or hardcoded values

## Implementation Todos

1. Create Xcode project structure with SwiftUI app template, configure for macOS 12.7
2. Implement DocumentManager class for file operations and recent files persistence
3. Build SidebarView with file list, hover-to-delete X button, and click-to-open functionality
4. Build EditorView using NSTextView wrapper with monospace font size 12 and baseline alignment
5. Assemble ContentView with split view layout connecting sidebar and editor
6. Add keyboard shortcuts for open, save, save as, zoom, and text formatting
7. Convert icon.png to .icns format and configure app icon


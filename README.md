# Evan's Notes App

A minimalist TextEdit clone for macOS 12.7+ with a sidebar for recent files.

## Features

- Clean, minimal interface with resizable sidebar
- Monospace font (size 12) for text editing
- Recent files sidebar with hover-to-delete
- Keyboard shortcuts for all operations:
  - Cmd+O: Open file
  - Cmd+S: Save file
  - Cmd+Shift+S: Save As
  - Cmd+= / Cmd++: Zoom in
  - Cmd+-: Zoom out
  - Cmd+B: Bold
  - Cmd+I: Italic
  - Cmd+U: Underline

## Building

### CLI Build (Recommended)
```bash
./build.sh
open build/EvansNotesApp.app
```

### Xcode Build
Open `EvansNotesApp.xcodeproj` in Xcode and build (Cmd+B) or run (Cmd+R).

## Project Structure

- `EvansNotesApp.swift` - Main app entry point with menu commands
- `ContentView.swift` - Main window with split view layout
- `SidebarView.swift` - Recent files sidebar
- `EditorView.swift` - Text editor using NSTextView
- `DocumentManager.swift` - File operations and state management
- `AppConstants.swift` - Shared constants


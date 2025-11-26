import SwiftUI

struct SidebarView: View {
    @EnvironmentObject var documentManager: DocumentManager
    @State private var hoveredIndex: Int?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // New Note button
            Button(action: {
                documentManager.createNewNote()
            }) {
                HStack {
                    Text("New Note")
                        .font(.custom("Menlo", size: 11))
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(documentManager.selectedFileIndex == nil ? Color.accentColor.opacity(0.2) : Color.clear)
            }
            .buttonStyle(PlainButtonStyle())
            
            Divider()
            
            // Recent files list
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(documentManager.recentFiles.enumerated()), id: \.element) { index, url in
                        FileRowView(
                            url: url,
                            isSelected: documentManager.selectedFileIndex == index,
                            isHovered: hoveredIndex == index,
                            onSelect: {
                                documentManager.selectFile(at: index)
                            },
                            onDelete: {
                                documentManager.closeFile(at: index)
                            },
                            onHover: { hovering in
                                hoveredIndex = hovering ? index : nil
                            }
                        )
                    }
                }
            }
        }
        .frame(minWidth: AppConstants.sidebarMinWidth, maxWidth: AppConstants.sidebarMaxWidth)
        .background(Color(NSColor.controlBackgroundColor))
    }
}

struct FileRowView: View {
    let url: URL
    let isSelected: Bool
    let isHovered: Bool
    let onSelect: () -> Void
    let onDelete: () -> Void
    let onHover: (Bool) -> Void
    
    var body: some View {
        HStack(spacing: 8) {
            Text(url.lastPathComponent)
                .font(.custom("Menlo", size: 11))
                .fontWeight(isSelected ? .semibold : .regular)
                .lineLimit(1)
                .truncationMode(.middle)
            
            Spacer()
            
            if isHovered {
                Button(action: onDelete) {
                    Image(systemName: "xmark")
                        .font(.system(size: 10))
                        .foregroundColor(Color(AppConstants.hoverDeleteColor))
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.trailing, 4)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isSelected ? Color.accentColor.opacity(0.2) : Color.clear)
        .contentShape(Rectangle())
        .onTapGesture {
            onSelect()
        }
        .onHover { hovering in
            onHover(hovering)
        }
    }
}


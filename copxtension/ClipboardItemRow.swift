import SwiftUI

struct ClipboardItemRow: View {
    let item: ClipboardEntry
    let onCopy: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(item.text)
                .font(.body)
                .lineLimit(4)
                .truncationMode(.tail)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 8) {
                Button(action: onCopy) {
                    Label("Kopyala", systemImage: "doc.on.doc")
                        .labelStyle(.iconOnly)
                }
                .help("Kopyala")

                Button(role: .destructive, action: onDelete) {
                    Label("Sil", systemImage: "trash")
                        .labelStyle(.iconOnly)
                }
                .help("Sil")
            }
            .buttonStyle(.borderless)
            .controlSize(.small)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

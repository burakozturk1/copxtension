import SwiftUI

struct ClipboardItemRow: View {
    let item: ClipboardEntry
    let image: NSImage?
    let onCopy: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            content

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

    @ViewBuilder
    private var content: some View {
        switch item.type {
        case .text:
            VStack(alignment: .leading, spacing: 6) {
                typeLabel("Metin", systemImage: "text.alignleft")

                Text(item.text ?? "")
                    .font(.body)
                    .lineLimit(4)
                    .truncationMode(.tail)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

        case .image:
            HStack(alignment: .top, spacing: 10) {
                thumbnail

                VStack(alignment: .leading, spacing: 6) {
                    typeLabel("Görsel", systemImage: "photo")

                    Text(imageDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var thumbnail: some View {
        Group {
            if let image {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "photo")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 64, height: 48)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
        )
    }

    private var imageDescription: String {
        guard let image else {
            return "PNG görsel"
        }

        return "\(Int(image.size.width)) x \(Int(image.size.height)) PNG"
    }

    private func typeLabel(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.caption)
            .foregroundStyle(.secondary)
    }
}

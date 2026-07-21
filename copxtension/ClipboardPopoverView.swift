import SwiftUI

struct ClipboardPopoverView: View {
    @ObservedObject var store: ClipboardStore

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()

            if store.items.isEmpty {
                emptyState
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(store.items) { item in
                            ClipboardItemRow(
                                item: item,
                                image: store.image(for: item),
                                onCopy: { store.copy(item) },
                                onDelete: { store.delete(item) }
                            )

                            Divider()
                                .padding(.leading, 14)
                        }
                    }
                }
            }
        }
        .frame(width: 380, height: 520)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.on.clipboard")
                .font(.title3)

            VStack(alignment: .leading, spacing: 2) {
                Text("copxtension")
                    .font(.headline)

                Text("\(store.items.count)/\(ClipboardStore.maxHistoryCount) öğe")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button(role: .destructive) {
                store.clear()
            } label: {
                Label("Tümünü Sil", systemImage: "trash")
            }
            .disabled(store.items.isEmpty)
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
        .padding(14)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "clipboard")
                .font(.system(size: 42))
                .foregroundStyle(.secondary)

            Text("Henüz içerik kopyalanmadı")
                .font(.headline)

            Text("Kopyaladığın metinler ve görseller burada lokal olarak listelenir.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 240)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

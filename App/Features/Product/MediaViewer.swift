import SafsafahCore
import SwiftUI

struct MediaViewer: View {
    let media: [ProductMedia]
    let label: String
    let onClose: (Int) -> Void
    @State private var page: Int?

    init(media: [ProductMedia], start: Int, label: String, onClose: @escaping (Int) -> Void) {
        self.media = media
        self.label = label
        self.onClose = onClose
        _page = State(initialValue: start)
    }

    var body: some View {
        Pager(count: media.count, page: $page) { index in
            let item = media[index]
            if item.isImage {
                ZoomableImage(url: item.url, label: label)
            } else if item.isVideo && index == page {
                VideoView(url: item.url)
            } else {
                VideoPoster(item: item) {}
            }
        }
        .ignoresSafeArea()
        .background(Color.black.ignoresSafeArea())
        .overlay(alignment: .top) {
            HStack {
                Button { onClose(page ?? 0) } label: {
                    Image(systemName: "xmark").foregroundStyle(.white).frame(width: 48, height: 48)
                        .background(Color.black.opacity(0.4), in: Circle())
                }
                .accessibilityLabel(L("إغلاق", "Close"))
                Spacer()
                if media.count > 1 {
                    Text(verbatim: "\((page ?? 0) + 1) / \(media.count)")
                        .font(.cairo(14, .bold)).foregroundStyle(.white)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color.black.opacity(0.4), in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(8)
        }
    }
}

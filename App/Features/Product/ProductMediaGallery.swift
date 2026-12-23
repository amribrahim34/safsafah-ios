import SafsafahCore
import SwiftUI

/// Swipeable images and videos with dots and a thumbnail strip. Tapping an image opens it full screen.
struct ProductMediaGallery: View {
    let media: [ProductMedia]
    let label: String
    @State private var page: Int? = 0
    @State private var playing: Int?
    @State private var viewer: ViewerStart?
    @Environment(\.openURL) private var openURL

    private var current: Int { page ?? 0 }

    var body: some View {
        if media.isEmpty {
            Color.primaryLight.frame(height: 300)
        } else {
            VStack(spacing: 0) {
                Pager(count: media.count, page: $page) { index in item(index) }
                    .frame(height: 300)
                    .background(Color.primaryLight)
                    .overlay(alignment: .bottom) { if media.count > 1 { dots.padding(.bottom, 10) } }
                if media.count > 1 { thumbnails }
            }
            // Swiping away stops the video.
            .onChange(of: page) { if playing != page { playing = nil } }
            .fullScreenCover(item: $viewer) { start in
                MediaViewer(media: media, start: start.id, label: label) { last in
                    viewer = nil
                    page = last
                }
            }
        }
    }

    @ViewBuilder private func item(_ index: Int) -> some View {
        let item = media[index]
        if item.isImage {
            Color.clear
                .overlay {
                    RemoteImage(url: item.url)
                }
                .contentShape(Rectangle())
                .onTapGesture { viewer = ViewerStart(id: index) }
                .accessibilityLabel(label)
        } else if item.isVideo && playing == index {
            VideoView(url: item.url)
        } else {
            VideoPoster(item: item) {
                // YouTube links can't play in the system player: open them in YouTube or the browser.
                if item.isYouTube {
                    if let url = URL(string: item.url) { openURL(url) }
                } else {
                    playing = index
                }
            }
        }
    }

    private var dots: some View {
        HStack(spacing: 5) {
            ForEach(media.indices, id: \.self) { index in
                Circle().fill(Color.white.opacity(index == current ? 1 : 0.5))
                    .frame(width: index == current ? 8 : 6, height: index == current ? 8 : 6)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
    }

    private var thumbnails: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(media.indices, id: \.self) { index in
                        thumbnail(media[index], selected: index == current)
                            .id(index)
                            .onTapGesture { withAnimation { page = index } }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
            .onChange(of: page) { withAnimation { proxy.scrollTo(current, anchor: .center) } }
        }
    }

    private func thumbnail(_ item: ProductMedia, selected: Bool) -> some View {
        let thumb = item.isImage ? item.url : item.thumbnail
        return Color.primaryLight
            .overlay {
                if let thumb {
                    AsyncImage(url: URL(string: thumb)) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        Color.clear
                    }
                }
            }
            .overlay {
                if !item.isImage {
                    Image(systemName: "play.fill").foregroundStyle(thumb != nil ? Color.white : .brandPrimary)
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10)
                .strokeBorder(selected ? Color.brandPrimary : .primaryLight, lineWidth: selected ? 2 : 1))
            .contentShape(Rectangle())
    }
}

private struct ViewerStart: Identifiable {
    let id: Int
}

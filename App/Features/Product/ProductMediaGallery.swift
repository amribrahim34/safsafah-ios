import AVKit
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
                    AsyncImage(url: URL(string: item.url)) { image in
                        image.resizable().scaledToFit()
                    } placeholder: {
                        Color.clear
                    }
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

/// Full-width pages that follow the layout direction.
private struct Pager<Page: View>: View {
    let count: Int
    @Binding var page: Int?
    @ViewBuilder let content: (Int) -> Page

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 0) {
                ForEach(0..<count, id: \.self) { index in
                    content(index).containerRelativeFrame([.horizontal, .vertical])
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $page)
    }
}

private struct VideoPoster: View {
    let item: ProductMedia
    let onPlay: () -> Void

    var body: some View {
        Button(action: onPlay) {
            Color.black
                .overlay {
                    if let thumb = item.thumbnail {
                        AsyncImage(url: URL(string: thumb)) { image in
                            image.resizable().scaledToFit()
                        } placeholder: {
                            Color.clear
                        }
                    }
                }
                .overlay {
                    Image(systemName: "play.fill").font(.system(size: 28)).foregroundStyle(Color.brandPrimary)
                        .frame(width: 64, height: 64)
                        .background(Color.white.opacity(0.9), in: Circle())
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L("تشغيل الفيديو", "Play video"))
    }
}

/// The system player, created when shown and paused when it leaves.
private struct VideoView: View {
    let url: String
    @State private var player: AVPlayer?

    var body: some View {
        VideoPlayer(player: player)
            .background(Color.black)
            .onAppear {
                if let url = URL(string: url) {
                    player = AVPlayer(url: url)
                    player?.play()
                }
            }
            .onDisappear { player?.pause() }
    }
}

private struct MediaViewer: View {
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

/// Pinch, pan and double-tap. At 1x drags are left to the pager.
private struct ZoomableImage: View {
    let url: String
    let label: String
    @State private var scale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var startScale: CGFloat?
    @State private var startOffset: CGSize?

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            AsyncImage(url: URL(string: url)) { image in
                image.resizable().scaledToFit()
            } placeholder: {
                ProgressView().tint(.white)
            }
            .frame(width: size.width, height: size.height)
            .scaleEffect(scale)
            .offset(offset)
            .contentShape(Rectangle())
            .onTapGesture(count: 2) {
                withAnimation {
                    scale = scale > 1 ? 1 : 2.5
                    offset = .zero
                }
            }
            .gesture(MagnifyGesture()
                .onChanged { value in
                    let start = startScale ?? scale
                    startScale = start
                    scale = min(max(start * value.magnification, 1), 5)
                    offset = clamp(offset, in: size)
                }
                .onEnded { _ in startScale = nil })
            .gesture(DragGesture()
                .onChanged { value in
                    let start = startOffset ?? offset
                    startOffset = start
                    offset = clamp(CGSize(width: start.width + value.translation.width,
                                          height: start.height + value.translation.height), in: size)
                }
                .onEnded { _ in startOffset = nil }, including: scale > 1 ? .all : .subviews)
        }
        .accessibilityLabel(label)
    }

    /// Keeps the zoomed picture from being dragged off the screen.
    private func clamp(_ raw: CGSize, in size: CGSize) -> CGSize {
        let maxX = size.width * (scale - 1) / 2
        let maxY = size.height * (scale - 1) / 2
        return CGSize(width: min(max(raw.width, -maxX), maxX), height: min(max(raw.height, -maxY), maxY))
    }
}

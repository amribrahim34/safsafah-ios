import AVKit
import SafsafahCore
import SwiftUI

struct VideoPoster: View {
    let item: ProductMedia
    let onPlay: () -> Void

    var body: some View {
        Button(action: onPlay) {
            Color.black
                .overlay {
                    if let thumb = item.thumbnail {
                        RemoteImage(url: thumb)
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
struct VideoView: View {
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

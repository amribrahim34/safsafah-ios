import SafsafahCore
import SwiftUI
import UIKit

/// What the share sheet shares: a name and the page's address on the website.
struct ShareTarget: Identifiable {
    let title, url: String
    var id: String { url }
}

struct ShareSheet: View {
    let target: ShareTarget
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var showSystemShare = false

    private var text: String { ShareLinks.plainText(url: target.url, title: target.title) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(L("مشاركة", "Share")).font(.cairo(16, .extraBold)).foregroundStyle(Color.ink)
            if !target.title.trimmingCharacters(in: .whitespaces).isEmpty {
                Text(target.title).font(.cairo(12)).foregroundStyle(Color.textSecondary).lineLimit(2).padding(.top, 2)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                option(L("واتساب", "WhatsApp"), 0x25D366, Image("ic_brand_whatsapp")) { open(.whatsapp) }
                option(L("ماسنجر", "Messenger"), 0x0084FF, Image("ic_brand_messenger")) {
                    // The system sheet stands in when Messenger is not installed.
                    guard let url = URL(string: "fb-messenger://share?link=\(ChatLinks.encode(target.url))") else { return }
                    openURL(url) { accepted in
                        if accepted { dismiss() } else { showSystemShare = true }
                    }
                }
                option(L("فيسبوك", "Facebook"), 0x1877F2, Image("ic_brand_facebook")) { open(.facebook) }
                option(L("تيليجرام", "Telegram"), 0x27A7E7, Image("ic_brand_telegram")) { open(.telegram) }
                option(L("إكس", "X"), 0x000000, Image("ic_brand_x")) { open(.x) }
                option(L("نسخ الرابط", "Copy link"), nil, Image(systemName: "link")) {
                    UIPasteboard.general.string = target.url
                    app.toast.show(L("تم نسخ الرابط", "Link copied"))
                    dismiss()
                }
                option(L("المزيد", "More"), 0x6B6B6B, Image(systemName: "ellipsis")) { showSystemShare = true }
            }
            .padding(.top, 16)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.top, 24)
        .background(Color.white)
        .presentationDetents([.height(290)])
        .sheet(isPresented: $showSystemShare, onDismiss: { dismiss() }) { SystemShare(text: text) }
    }

    private func open(_ network: ShareLinks.Network) {
        if let url = URL(string: ShareLinks.href(network, url: target.url, title: target.title)) { openURL(url) }
        dismiss()
    }

    private func option(_ label: String, _ rgb: UInt32?, _ icon: Image, action: @escaping () -> Void) -> some View {
        let color = rgb.map {
            Color(red: Double($0 >> 16 & 0xFF) / 255, green: Double($0 >> 8 & 0xFF) / 255, blue: Double($0 & 0xFF) / 255)
        } ?? .brandPrimary
        return Button(action: action) {
            VStack(spacing: 6) {
                icon.renderingMode(.template).resizable().scaledToFit().frame(width: 24, height: 24)
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(color, in: Circle())
                Text(label).font(.cairo(11)).foregroundStyle(Color.ink).lineLimit(1)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct SystemShare: UIViewControllerRepresentable {
    let text: String

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [text], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

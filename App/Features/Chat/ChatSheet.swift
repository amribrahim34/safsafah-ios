import SafsafahCore
import SwiftUI

private let whatsAppGreen = Color(red: 0x25 / 255, green: 0xD3 / 255, blue: 0x66 / 255)
private let messengerBlue = Color(red: 0, green: 0x84 / 255, blue: 1)

func chatAvailable(_ settings: AppSettings?) -> Bool {
    ChatLinks.whatsappNumber(settings?.whatsApp).count >= 8 || ChatLinks.messengerURL(settings?.facebook) != nil
}

/// The floating WhatsApp button.
struct ChatLauncher: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image("ic_brand_whatsapp").renderingMode(.template).resizable().scaledToFit()
                .frame(width: 28, height: 28).foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(whatsAppGreen, in: Circle())
                .shadow(color: .black.opacity(0.25), radius: 5, y: 3)
        }
        .accessibilityLabel(L("تحدثي معنا", "Chat with us"))
    }
}

struct ChatSheet: View {
    /// The address that goes with the message.
    let pageURL: String
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var message = ""

    var body: some View {
        let number = app.settings?.whatsApp
        let hasWhatsApp = ChatLinks.whatsappNumber(number).count >= 8
        let messenger = ChatLinks.messengerURL(app.settings?.facebook)
        return ScrollView {
            VStack(spacing: 0) {
                header
                VStack(spacing: 12) {
                    Text(L("أهلاً بكِ في صفصافة 👋 اكتبي سؤالك وهنكمل معاكِ على واتساب.",
                           "Welcome to Safsafah 👋 Write your question and we will continue on WhatsApp."))
                        .font(.cairo(14)).foregroundStyle(Color.ink)
                        .padding(12)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if hasWhatsApp { whatsApp(number) }
                    if hasWhatsApp && messenger != nil {
                        HStack(spacing: 12) {
                            Color.dividerLine.frame(height: 1)
                            Text(L("أو", "or")).font(.cairo(11)).foregroundStyle(Color.textSecondary)
                            Color.dividerLine.frame(height: 1)
                        }
                    }
                    if let messenger {
                        Button { open(messenger) } label: {
                            button(Image("ic_brand_messenger"), L("كلمينا على ماسنجر", "Message us on Messenger"),
                                   tint: messengerBlue, text: .ink, background: .white)
                        }
                    }
                }
                .padding(16)
                .background(Color.sectionBg)
            }
        }
        .background(Color.white)
        .presentationDetents([.large])
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image("ic_brand_whatsapp").renderingMode(.template).resizable().scaledToFit()
                .frame(width: 26, height: 26).foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(Color.white.opacity(0.18), in: Circle())
            VStack(alignment: .leading, spacing: 0) {
                Text(L("صفصافة", "Safsafah")).font(.cairo(16, .extraBold)).foregroundStyle(.white)
                Text(L("فريق خدمة العملاء", "Customer care team"))
                    .font(.cairo(12)).foregroundStyle(.white.opacity(0.85))
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(whatsAppGreen)
    }

    private func whatsApp(_ number: String?) -> some View {
        let replies = [
            L("عايزة أعرف سعر منتج", "I want a product's price"),
            L("عايزة أتابع طلبي", "I want to track my order"),
            L("محتاجة ترشيح لبشرتي", "Recommend something for my skin"),
        ]
        return VStack(alignment: .leading, spacing: 12) {
            FlowLayout {
                ForEach(replies, id: \.self) { reply in
                    Button(reply) { message = reply }
                        .font(.cairo(12, .medium)).foregroundStyle(Color.ink)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(Color.white, in: Capsule())
                }
            }
            TextField(L("اكتبي رسالتك هنا...", "Type your message here..."),
                      text: Binding(get: { message }, set: { message = String($0.prefix(500)) }), axis: .vertical)
                .lineLimit(3...5)
                .font(.cairo(16))
                .padding(12)
                .frame(minHeight: 96, alignment: .top)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray, lineWidth: 1))
            Text(L("هنبعت معاكِ رابط الصفحة اللي أنتِ عليها.", "We will send the link of the page you are on."))
                .font(.cairo(11)).foregroundStyle(Color.textSecondary)
            Button {
                let blank = message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                let link = ChatLinks.whatsappURL(
                    number: number,
                    message: blank ? L("مرحباً صفصافة، عندي استفسار.", "Hello Safsafah, I have a question.") : message,
                    pageURL: pageURL, pageLabel: L("رابط الصفحة:", "Page link:")
                )
                if let link { open(link) }
            } label: {
                button(Image("ic_brand_whatsapp"), L("ابدئي المحادثة على واتساب", "Start the chat on WhatsApp"),
                       tint: .white, text: .white, background: whatsAppGreen)
            }
        }
    }

    private func button(_ icon: Image, _ label: String, tint: Color, text: Color, background: Color) -> some View {
        HStack(spacing: 8) {
            icon.renderingMode(.template).resizable().scaledToFit().frame(width: 20, height: 20).foregroundStyle(tint)
            Text(label).font(.cairo(14, .bold)).foregroundStyle(text)
        }
        .frame(maxWidth: .infinity).frame(height: 52)
        .background(background, in: RoundedRectangle(cornerRadius: 12))
    }

    private func open(_ link: String) {
        if let url = URL(string: link) { openURL(url) }
        dismiss()
    }
}

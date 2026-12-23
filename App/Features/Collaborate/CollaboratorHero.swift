import SafsafahCore
import SwiftUI

/// The headline, the pitch and the apply button.
struct CollaboratorHero: View {
    let onApply: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(L("شارك ما تحبه، واربح من كل طلب.", "Share what you love. Earn on every order."))
                .font(.cairo(24, .extraBold)).foregroundStyle(.white)
            Text(L("انضم إلى برنامج التعاون مع صفصافة. تحصل على كود خصم باسمك تشاركه مع متابعيك. يوفّرون في طلباتهم، وأنت تربح عمولة على كل طلب يتم بكودك.",
                   "Join the Safsafah collaboration program. You get a personal promo code to share with your followers. They save on their order, and you earn a commission on every order placed with your code."))
                .font(.cairo(16)).foregroundStyle(.white.opacity(0.85)).padding(.top, 8)
            if let onApply {
                Button(action: onApply) {
                    Text(L("قدّم طلب الانضمام", "Apply to join")).font(.cairo(14, .bold)).foregroundStyle(Color.ink)
                        .padding(.horizontal, 24).frame(height: 48)
                        .background(Color.white, in: Capsule())
                }
                .padding(.top, 16)
            }
            Color.clear
                .aspectRatio(16 / 10, contentMode: .fit)
                .overlay { Image("banner_collaborate").resizable().scaledToFill() }
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.top, 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.ink)
    }
}

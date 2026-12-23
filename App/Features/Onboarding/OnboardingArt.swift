import SafsafahCore
import SwiftUI

/// The picture above each page's text: a small preview of the feature, drawn with the app's own look.
struct OnboardingArt: View {
    let page: OnboardingPage

    var body: some View {
        ZStack {
            Circle().fill(Color.white.opacity(0.6)).frame(width: 260, height: 260).offset(x: -90, y: -70)
            Circle().fill(Color.sage.opacity(0.18)).frame(width: 180, height: 180).offset(x: 110, y: 90)
            content.padding(24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(page == .routines ? Color.sand : .primaryLight)
        .clipShape(RoundedRectangle(cornerRadius: 32))
        // Decoration only: the text below says it all.
        .accessibilityHidden(true)
    }

    @ViewBuilder private var content: some View {
        switch page {
        case .welcome: welcome
        case .quiz: quiz
        case .routines: routine
        case .support: support
        }
    }

    private var welcome: some View {
        VStack(spacing: 20) {
            Image("logo_brand").resizable().scaledToFit().frame(width: 190)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            HStack(spacing: 8) {
                Pill(text: L("البشرة", "Skin"), background: .white)
                Pill(text: L("الشعر", "Hair"), background: .white)
                Pill(text: L("المفضلة ♥", "Favorites ♥"), background: .white)
            }
        }
    }

    private var quiz: some View {
        VStack(spacing: 10) {
            answer(L("بشرة دهنية", "Oily skin"), picked: false)
            answer(L("بشرة مختلطة", "Combination skin"), picked: true)
            answer(L("بشرة جافة", "Dry skin"), picked: false)
        }
        .frame(maxWidth: 250)
    }

    private func answer(_ text: String, picked: Bool) -> some View {
        HStack {
            Text(text).font(.cairo(15, picked ? .bold : .medium)).foregroundStyle(Color.ink)
            Spacer()
            if picked { Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.brandPrimary) }
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(picked ? Color.brandPrimary : .clear, lineWidth: 2))
    }

    private var routine: some View {
        VStack(spacing: 10) {
            step(1, "drop.fill", L("غسول", "Cleanser"), L("☀️ 🌙", "☀️ 🌙"))
            step(2, "sparkles", L("سيروم", "Serum"), "🌙")
            step(3, "sun.max.fill", L("واقي الشمس", "Sunscreen"), "☀️")
        }
        .frame(maxWidth: 270)
    }

    private func step(_ number: Int, _ icon: String, _ name: String, _ when: String) -> some View {
        HStack(spacing: 12) {
            Text(verbatim: "\(number)").font(.cairo(14, .extraBold)).foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(Color.brandPrimary, in: Circle())
            Image(systemName: icon).foregroundStyle(Color.brandPrimary).frame(width: 22)
            Text(name).font(.cairo(15, .bold)).foregroundStyle(Color.ink)
            Spacer()
            Text(verbatim: when).font(.system(size: 14))
        }
        .padding(.horizontal, 14)
        .frame(height: 56)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
    }

    private var support: some View {
        VStack(spacing: 12) {
            bubble(L("المنتج ده مناسب لبشرتي؟", "Is this right for my skin?"), mine: true)
            bubble(L("أكيد، قوليلنا نوع بشرتك", "Sure, tell us your skin type"), mine: false)
            HStack(spacing: 28) {
                feature(Image("ic_brand_whatsapp"), Color.whatsAppGreen)
                feature(Image("ic_cash"), Color.brandPrimary)
                feature(Image("ic_truck"), Color.brandPrimary)
            }
            .padding(.top, 10)
        }
        .frame(maxWidth: 280)
    }

    private func bubble(_ text: String, mine: Bool) -> some View {
        Text(text).font(.cairo(14, .medium)).foregroundStyle(mine ? Color.white : .ink)
            .padding(.horizontal, 14).padding(.vertical, 10)
            .background(mine ? Color.brandPrimary : .white, in: RoundedRectangle(cornerRadius: 16))
            .frame(maxWidth: .infinity, alignment: mine ? .leading : .trailing)
    }

    private func feature(_ image: Image, _ color: Color) -> some View {
        image.renderingMode(.template).resizable().scaledToFit().frame(width: 26, height: 26)
            .foregroundStyle(.white)
            .frame(width: 52, height: 52)
            .background(color, in: Circle())
    }
}

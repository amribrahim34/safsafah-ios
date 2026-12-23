import SafsafahCore
import SwiftUI

/// The first launch: what the app does, in four swipeable pages.
struct OnboardingScreen: View {
    @Environment(AppRouter.self) private var router
    @State private var page: Int? = 0

    private let pages = OnboardingPage.allCases
    private var current: Int { page ?? 0 }
    private var isLast: Bool { current == pages.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            topRow
            Pager(count: pages.count, page: $page) { index in slide(pages[index]) }
            dots.padding(.vertical, 16)
            buttons.padding(.horizontal, 24).padding(.bottom, 16)
        }
        .background(Color.white)
    }

    private var topRow: some View {
        HStack {
            LanguageSwitch().frame(width: 190)
            Spacer()
            Button(L("تخطي", "Skip")) { router.finishOnboarding(.home) }
                .font(.cairo(14, .bold)).foregroundStyle(Color.textSecondary)
                .frame(minHeight: 44)
                .opacity(isLast ? 0 : 1)
                .disabled(isLast)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 8)
    }

    private func slide(_ page: OnboardingPage) -> some View {
        VStack(spacing: 14) {
            OnboardingArt(page: page)
            Text(page.title).font(.cairo(24, .extraBold)).foregroundStyle(Color.ink)
                .padding(.top, 10)
            Text(page.message).font(.cairo(15)).foregroundStyle(Color.textSecondary)
                // Never cut off: the picture gives up height instead.
                .fixedSize(horizontal: false, vertical: true)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)
    }

    private var dots: some View {
        HStack(spacing: 8) {
            ForEach(pages.indices, id: \.self) { index in
                Capsule().fill(index == current ? Color.brandPrimary : .dividerLine)
                    .frame(width: index == current ? 24 : 8, height: 8)
            }
        }
        .animation(.easeOut(duration: 0.2), value: current)
        .accessibilityHidden(true)
    }

    private var buttons: some View {
        VStack(spacing: 6) {
            PrimaryButton(title: isLast ? L("ابدئي اختبار البشرة", "Take the skin quiz") : L("التالي", "Next"),
                          cornerRadius: 26, fontSize: 16) {
                if isLast {
                    router.finishOnboarding(.quiz)
                } else {
                    withAnimation { page = current + 1 }
                }
            }
            Button(L("تصفحي المتجر", "Browse the shop")) { router.finishOnboarding(.home) }
                .font(.cairo(14, .bold)).foregroundStyle(Color.brandPrimary)
                .frame(minHeight: 44)
                .opacity(isLast ? 1 : 0)
                .disabled(!isLast)
        }
    }
}

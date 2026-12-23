import SafsafahCore
import SwiftUI

/// Logo, a search field that opens the catalog's search, and the favorites.
struct TopBar: View {
    static let height: CGFloat = 64
    let app: AppModel

    var body: some View {
        HStack(spacing: 0) {
            Button { app.navigate(.home) } label: {
                Image("logo_brand").resizable().scaledToFit().frame(width: 88)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .accessibilityLabel("SAFSAFAH")
            .padding(.horizontal, 12)

            Button {
                app.catalog.focusSearch = true
                app.navigate(.products)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.brandPrimary)
                    Text(L("ابحث عن منتج أو ماركة", "Search products or brands"))
                        .font(.cairo(14)).foregroundStyle(Color.textSecondary).lineLimit(1)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .frame(height: 40)
                .background(Color.sectionBg, in: Capsule())
                .overlay(Capsule().stroke(Color.dividerLine, lineWidth: 1))
            }

            Button { app.navigate(.favorites) } label: {
                Image(systemName: "heart").font(.system(size: 20))
                    .foregroundStyle(Color.ink)
                    .badged(app.favoriteIds.count, color: .heartColor)
                    .frame(width: 48, height: 48)
            }
            .accessibilityLabel(L("المفضلة", "Favorites"))
            .padding(.trailing, 4)
        }
        .frame(height: Self.height)
        .background(Color.white)
    }
}

struct BottomBar: View {
    let app: AppModel

    var body: some View {
        HStack(spacing: 8) {
            tab(.home, L("الرئيسية", "Home"), Image(systemName: "house.fill"))
            tab(.products, L("المنتجات", "Catalog"), Image("ic_grid"))
            tab(.cart, L("السلة", "Cart"), Image(systemName: "cart.fill"), badge: app.cartCount)
            tab(.account, L("حسابي", "Account"), Image(systemName: "person.fill"))
        }
        .padding(.top, 10)
        .padding(.bottom, 4)
        .background(Color.white)
    }

    private func tab(_ screen: Screen, _ label: String, _ icon: Image, badge: Int = 0) -> some View {
        let selected = app.screen == screen
        return Button { app.navigate(screen) } label: {
            VStack(spacing: 4) {
                icon.resizable().scaledToFit().frame(width: 22, height: 22)
                    .badged(badge, color: .brandPrimary)
                    .frame(width: 64, height: 32)
                    .background(selected ? Color.primaryLight : .clear, in: Capsule())
                Text(label).font(.cairo(12, selected ? .bold : .medium))
            }
            .foregroundStyle(selected ? Color.brandPrimary : Color.textSecondary)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

extension View {
    /// A small count in the top trailing corner; nothing for zero.
    func badged(_ count: Int, color: Color) -> some View {
        overlay(alignment: .topTrailing) {
            if count > 0 {
                Text(verbatim: "\(count)")
                    .font(.cairo(10, .bold)).foregroundStyle(.white)
                    .padding(.horizontal, 4)
                    .frame(minWidth: 16, minHeight: 16)
                    .background(color, in: Capsule())
                    .fixedSize()
                    .offset(x: 8, y: -6)
            }
        }
    }
}

private struct ScrollTopKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

/// A vertical page under the header: the header slides away going down and returns on the way up.
struct ChromeScrollView<Content: View>: View {
    @Environment(AppModel.self) private var app
    private let content: Content
    @State private var lastTop: CGFloat = 0

    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        ScrollView {
            content.background(GeometryReader { geometry in
                Color.clear.preference(key: ScrollTopKey.self, value: geometry.frame(in: .named("page")).minY)
            })
        }
        .coordinateSpace(name: "page")
        .onPreferenceChange(ScrollTopKey.self) { top in
            // Bouncing past the top does not count as scrolling.
            let clamped = min(top, 0)
            let offset = min(max(app.headerOffset + clamped - lastTop, -TopBar.height), 0)
            lastTop = clamped
            if offset != app.headerOffset { app.headerOffset = offset }
        }
    }
}

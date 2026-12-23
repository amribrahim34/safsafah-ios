import SafsafahCore
import SwiftUI

enum AppTab: String, CaseIterable {
    case home, products, cart, account

    var title: String {
        switch self {
        case .home: return L("الرئيسية", "Home")
        case .products: return L("المنتجات", "Products")
        case .cart: return L("السلة", "Cart")
        case .account: return L("حسابي", "Account")
        }
    }

    var icon: String {
        switch self {
        case .home: return "house"
        case .products: return "square.grid.2x2"
        case .cart: return "cart"
        case .account: return "person"
        }
    }
}

struct RootView: View {
    /// `-screen <name>` picks the first tab (used by CI screenshots).
    @State private var tab = UserDefaults.standard.string(forKey: "screen").flatMap(AppTab.init) ?? .home

    var body: some View {
        TabView(selection: $tab) {
            ForEach(AppTab.allCases, id: \.self) { item in
                Text(item.title)
                    .font(.cairo(22, .bold))
                    .foregroundStyle(Color.ink)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.screenBackground)
                    .tabItem { Label(item.title, systemImage: item.icon) }
                    .tag(item)
            }
        }
        .tint(.brandPrimary)
    }
}

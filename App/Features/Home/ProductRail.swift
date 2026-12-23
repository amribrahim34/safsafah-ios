import SafsafahCore
import SwiftUI

/// A titled row of product cards that swipes sideways, ending in a "View all" card.
struct ProductRail: View {
    let title: String
    let products: [Product]
    let filters: CatalogFilters
    @Environment(AppModel.self) private var app
    @Environment(FavoritesModel.self) private var favorites

    var body: some View {
        if !products.isEmpty {
            let actions = app.cardActions
            VStack(spacing: 0) {
                SectionHeader(title: title, action: L("المزيد", "View all")) { app.openCatalog(filters) }
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 12) {
                        ForEach(products) { product in
                            ProductCard(product: product, isFavorite: favorites.ids.contains(product.id),
                                        actions: actions)
                                .frame(width: 168)
                        }
                        ViewAllCard { app.openCatalog(filters) }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 4)
                }
            }
            .padding(.bottom, 16)
            .background(Color.sectionBg)
        }
    }
}

private struct ViewAllCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: "arrow.forward").foregroundStyle(Color.brandPrimary)
                    .frame(width: 44, height: 44)
                    .background(Color.primaryLight, in: Circle())
                Text(L("عرض الكل", "View all")).font(.cairo(14, .bold)).foregroundStyle(Color.brandPrimary)
            }
            .frame(width: 96, height: 260)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

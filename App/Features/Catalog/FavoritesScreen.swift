import SafsafahCore
import SwiftUI

struct FavoritesScreen: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        if app.favoriteProducts.isEmpty {
            VStack(spacing: 16) {
                Image(systemName: "heart").font(.system(size: 70)).foregroundStyle(Color.heartColor.opacity(0.2))
                Text(L("قائمة المفضلة فارغة.", "Favorites is empty."))
                    .font(.cairo(16)).foregroundStyle(Color.textSecondary).multilineTextAlignment(.center)
            }
            .padding(24)
        } else {
            ChromeScrollView {
                let actions = app.cardActions
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12, alignment: .top), GridItem(.flexible(), alignment: .top)],
                          spacing: 12) {
                    ForEach(app.favoriteProducts) { product in
                        ProductCard(product: product, isFavorite: true, actions: actions)
                    }
                }
                .padding(12)
            }
        }
    }
}

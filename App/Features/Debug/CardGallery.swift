import SafsafahCore
import SwiftUI

/// Every card state at once, for CI screenshots (`-screen cards`). No screen links here.
struct CardGallery: View {
    @Environment(AppModel.self) private var app

    private var samples: [Product] {
        let image = "https://api.safsafah.com/storage/categories/skin-care1.png"
        return [
            Product(id: "sample-1", nameAr: "سيروم فروة الرأس بإكليل الجبل 20 مل", nameEn: "Rosemary PDRN Scalp Serum 20ml",
                    price: 450, rating: 4.8, imageUrl: image, originalPrice: 520, discountPercentage: 13,
                    isRecommended: true),
            Product(id: "sample-2", nameAr: "غسول للوجه", nameEn: "Face Cleanser", price: 1250, imageUrl: image,
                    inStock: false),
        ]
    }

    var body: some View {
        ChromeScrollView {
            VStack(spacing: 12) {
                ProductPairs(products: samples, favoriteIds: app.favoriteIds, actions: actions(guest: true))
                ProductPairs(products: samples, favoriteIds: ["sample-1"], actions: actions(guest: false))
                CartStepperControl(qty: 2, onChangeQty: { _ in }, height: 44) { EmptyView() }
            }
            .padding(.vertical, 12)
        }
        .onAppear {
            app.toast.show(L("تمت إضافة غسول للوجه إلى السلة", "Face Cleanser added to cart"), seconds: 60)
        }
    }

    private func actions(guest: Bool) -> CardActions {
        CardActions(
            onOpen: { _ in }, onToggleFavorite: app.toggleFavorite, onAddToCart: app.addToCart,
            onOrderNow: guest ? app.addToCart : nil, qty: app.qty, onChangeQty: app.setQty
        )
    }
}

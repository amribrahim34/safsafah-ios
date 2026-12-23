import SafsafahCore
import SwiftUI

/// What a product card can do. `onOrderNow` is nil for signed-in shoppers, as on the website.
struct CardActions {
    let onOpen: (Product) -> Void
    let onToggleFavorite: (Product) -> Void
    let onAddToCart: (Product) -> Void
    var onOrderNow: ((Product) -> Void)?
    var qty: (String) -> Int = { _ in 0 }
    var isAdding: (String) -> Bool = { _ in false }
    var onChangeQty: (Product, Int) -> Void = { _, _ in }
}

/// The website's product card.
struct ProductCard: View {
    let product: Product
    let isFavorite: Bool
    let actions: CardActions

    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
        VStack(spacing: 0) {
            picture
            VStack(alignment: .leading, spacing: 0) {
                Text(product.name(isArabic))
                    .font(.cairo(12, .bold)).foregroundStyle(Color.textPrimary)
                    .lineLimit(2, reservesSpace: true)
                // Both prices share a line, so cards in a row stay level with or without a discount.
                HStack(spacing: 6) {
                    Text(formatPrice(product.price)).font(.cairo(14, .extraBold)).foregroundStyle(Color.textPrimary)
                    if product.hasDiscount {
                        Text(formatPrice(product.originalPrice))
                            .font(.cairo(11, .medium)).strikethrough().foregroundStyle(Color.textSecondary)
                    }
                }
                .lineLimit(1)
                .padding(.top, 2)
                buttons.padding(.top, 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 10)
            .padding(.top, 6)
            .padding(.bottom, 8)
        }
        .background(Color.surfaceFill)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(border)
        .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .onTapGesture { actions.onOpen(product) }
    }

    private var border: some View {
        let color: Color = product.isRecommended ? .brandPrimary : isFavorite ? .heartColor : .dividerLine
        return RoundedRectangle(cornerRadius: 16)
            .strokeBorder(color, lineWidth: product.isRecommended || isFavorite ? 2 : 1)
    }

    /// A square picture across the whole card: the product is what shoppers look at first.
    private var picture: some View {
        Color.white
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                AsyncImage(url: URL(string: product.imageUrl)) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    Color.clear
                }
                .padding(2)
                .accessibilityLabel(product.name(isArabic))
            }
            .clipped()
            .overlay(alignment: .topLeading) {
                Button { actions.onToggleFavorite(product) } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 16))
                        .foregroundStyle(isFavorite ? Color.heartColor : Color.textSecondary)
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.92), in: Circle())
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L("المفضلة", "Favorite"))
                .padding(4)
            }
            .overlay(alignment: .topTrailing) { ProductBadge(product: product).padding(8) }
            .overlay(alignment: .bottomLeading) {
                if product.rating > 0 {
                    HStack(spacing: 3) {
                        Image(systemName: "star.fill").font(.system(size: 10)).foregroundStyle(Color.starColor)
                        Text(verbatim: "\(product.rating)").font(.cairo(11, .medium)).foregroundStyle(Color.textSecondary)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.92), in: Capsule())
                    .padding(6)
                }
            }
    }

    @ViewBuilder private var buttons: some View {
        if !product.inStock {
            Text(L("غير متوفر", "Out of stock"))
                .font(.cairo(12, .medium)).foregroundStyle(Color.textPrimary.opacity(0.38))
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.textPrimary.opacity(0.12), lineWidth: 1))
        } else {
            CartStepperControl(
                qty: actions.qty(product.id),
                isAdding: actions.isAdding(product.id),
                onChangeQty: { actions.onChangeQty(product, $0) },
                height: 40
            ) { addButtons }
            .frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder private var addButtons: some View {
        if let orderNow = actions.onOrderNow {
            HStack(spacing: 6) {
                Button { orderNow(product) } label: {
                    filled(Text(L("اطلب الآن", "Order now")), .terracotta)
                }
                Button { actions.onAddToCart(product) } label: {
                    Image(systemName: "cart.fill").font(.system(size: 15)).foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: 10))
                }
                .accessibilityLabel(L("أضف للسلة", "Add to cart"))
            }
            .buttonStyle(.plain)
        } else {
            Button { actions.onAddToCart(product) } label: {
                filled(HStack(spacing: 6) {
                    Image(systemName: "cart.fill").font(.system(size: 13))
                    Text(L("أضف للسلة", "Add to cart"))
                }, .brandPrimary)
            }
            .buttonStyle(.plain)
        }
    }

    private func filled(_ label: some View, _ color: Color) -> some View {
        label
            .font(.cairo(12, .medium)).foregroundStyle(.white).lineLimit(1)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(color, in: RoundedRectangle(cornerRadius: 10))
    }
}

/// Like the website, a discounted recommendation shows both.
struct ProductBadge: View {
    let product: Product

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            if product.isRecommended { label(L("موصى به", "Recommended"), .brandPrimary) }
            // The left-to-right mark keeps the minus sign in front of the number in Arabic.
            if product.hasDiscount { label("\u{200E}-\(product.discountPercentage ?? 0)%", .discountRed) }
        }
    }

    private func label(_ text: String, _ color: Color) -> some View {
        Text(verbatim: text)
            .font(.cairo(11, .bold)).foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(color, in: Capsule())
    }
}

/// Two cards to a row, for sections inside a scrolling page.
struct ProductPairs: View {
    let products: [Product]
    let favoriteIds: Set<String>
    let actions: CardActions

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12, alignment: .top), GridItem(.flexible(), alignment: .top)],
                  spacing: 12) {
            ForEach(products) { product in
                ProductCard(product: product, isFavorite: favoriteIds.contains(product.id), actions: actions)
            }
        }
        .padding(.horizontal, 16)
    }
}

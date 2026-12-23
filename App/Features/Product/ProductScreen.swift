import SafsafahCore
import SwiftUI

/// The product page. It covers the header and the bottom bar.
struct ProductScreen: View {
    let id: String
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router
    @Environment(CartModel.self) private var cart
    @Environment(FavoritesModel.self) private var favorites
    @State private var details: Product?
    @State private var error: String?

    var body: some View {
        Group {
            // Show the listed copy while the full details (all media, video) arrive.
            if let product = details ?? app.listed(id) {
                content(product)
            } else if let error {
                VStack(spacing: 8) {
                    Text(error).font(.cairo(14)).foregroundStyle(Color.textSecondary).multilineTextAlignment(.center)
                    Button(L("إعادة المحاولة", "Retry")) { Task { await load() } }.font(.cairo(14, .medium))
                }
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .topLeading) { back.padding(4) }
            } else {
                ProgressView().tint(.brandPrimary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .overlay(alignment: .topLeading) { back.padding(4) }
            }
        }
        .background(Color.screenBackground)
        .task { await load() }
    }

    @MainActor
    private func load() async {
        error = nil
        do {
            details = try await app.products.details(id: id)
        } catch is CancellationError {
        } catch let problem {
            error = userMessage(problem)
        }
    }

    private var back: some View {
        Button { router.productId = nil } label: { barIcon("arrow.backward") }
            .accessibilityLabel(L("رجوع", "Back"))
    }

    private func barIcon(_ name: String, _ color: Color = .textPrimary) -> some View {
        Image(systemName: name).font(.system(size: 20)).foregroundStyle(color).frame(width: 48, height: 48)
    }

    private func content(_ product: Product) -> some View {
        let isArabic = AppLanguage.current() == .ar
        let favorite = favorites.ids.contains(product.id)
        return VStack(spacing: 0) {
            HStack(spacing: 0) {
                back
                Text(product.brand(isArabic)).font(.cairo(20, .bold)).foregroundStyle(Color.textPrimary).lineLimit(1)
                    .padding(.horizontal, 8)
                Spacer(minLength: 0)
                Button {
                    router.shareTarget = ShareTarget(title: product.name(isArabic),
                                                  url: Site.productURL(product.slug(isArabic)))
                } label: {
                    barIcon("square.and.arrow.up")
                }
                .accessibilityLabel(L("مشاركة", "Share"))
                Button { favorites.toggle(product) } label: {
                    barIcon(favorite ? "heart.fill" : "heart", favorite ? .heartColor : .textPrimary)
                }
                .accessibilityLabel(L("المفضلة", "Favorite"))
            }
            .padding(.horizontal, 4)
            .frame(height: 64)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ProductMediaGallery(media: product.gallery(), label: product.name(isArabic))
                        .id(product.gallery().count)
                    info(product, isArabic).padding(16)
                }
            }

            cartBar(product)
        }
    }

    private func info(_ product: Product, _ isArabic: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(product.brand(isArabic)).font(.cairo(16, .bold)).foregroundStyle(Color.brandPrimary)
                Spacer()
                Text(product.category(isArabic)).font(.cairo(14)).foregroundStyle(Color.textSecondary)
            }
            Text(product.name(isArabic)).font(.cairo(20, .bold)).foregroundStyle(Color.textPrimary).padding(.top, 8)
            HStack(spacing: 8) {
                Text(formatPrice(product.price)).font(.cairo(26, .extraBold)).foregroundStyle(Color.ink)
                if product.hasDiscount {
                    Text(formatPrice(product.originalPrice)).font(.cairo(14)).strikethrough()
                        .foregroundStyle(Color.textSecondary)
                    ProductBadge(product: notRecommended(product))
                }
                Spacer(minLength: 0)
                if product.reviewsCount > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill").foregroundStyle(Color.starColor)
                        Text(verbatim: "\(product.rating)").font(.cairo(14, .bold))
                        Text(verbatim: "(\(product.reviewsCount) \(isArabic ? "تقييم" : "reviews"))")
                            .font(.cairo(12)).foregroundStyle(Color.textSecondary)
                    }
                }
            }
            .padding(.top, 8)

            VStack(alignment: .leading, spacing: 8) {
                chip("face.smiling", product.skinType(isArabic))
                chip("info.circle", product.skinConcern(isArabic))
                // Hair products: their types and concerns come apart from the skin ones.
                if !product.hairType(isArabic).isEmpty {
                    chip("face.smiling", "\(L("نوع الشعر", "Hair Type")): \(product.hairType(isArabic))")
                }
                if !product.hairConcern(isArabic).isEmpty {
                    chip("info.circle", "\(L("مشاكل الشعر", "Hair Concerns")): \(product.hairConcern(isArabic))", .brandAccent)
                }
            }
            .padding(.top, 16)

            TrustList().padding(.top, 12)
            Color.primaryLight.frame(height: 1).padding(.vertical, 16)

            Text(isArabic ? "الوصف" : "Description").font(.cairo(16, .bold)).foregroundStyle(Color.brandPrimary)
            Text(product.description(isArabic)).font(.cairo(14)).lineSpacing(2)
                .foregroundStyle(Color.textPrimary.opacity(0.8)).padding(.top, 8)

            if !product.ingredients.isEmpty {
                Text(isArabic ? "المكونات الأساسية" : "Key Ingredients")
                    .font(.cairo(16, .bold)).foregroundStyle(Color.brandPrimary).padding(.top, 20)
                FlowLayout {
                    ForEach(Array(product.ingredients.enumerated()), id: \.offset) { _, ingredient in
                        Text(ingredient).font(.cairo(14, .medium)).foregroundStyle(Color.textSecondary)
                            .padding(.horizontal, 12).frame(minHeight: 32)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.dividerLine, lineWidth: 1))
                    }
                }
                .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func notRecommended(_ product: Product) -> Product {
        var copy = product
        copy.isRecommended = false
        return copy
    }

    @ViewBuilder private func chip(_ icon: String, _ text: String, _ color: Color = .brandPrimary) -> some View {
        if !text.isEmpty {
            HStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 14))
                Text(text).font(.cairo(14, .medium))
            }
            .foregroundStyle(color)
            .padding(.horizontal, 12).padding(.vertical, 4)
            .frame(minHeight: 32)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.dividerLine, lineWidth: 1))
        }
    }

    private func cartBar(_ product: Product) -> some View {
        let qty = cart.qty(product.id)
        return HStack(spacing: 12) {
            if qty > 0 {
                // In the cart: quantity stepper + "View cart", kept in sync with the cart.
                CartStepperControl(qty: qty, onChangeQty: { cart.setQty(product.id, $0) }, color: .brandPrimary, height: 50) {
                    EmptyView()
                }
                Button { router.cartOpen = true } label: {
                    barButton("checkmark.circle.fill", L("في السلة · عرض السلة", "In cart · View cart"),
                              Color(red: 0x1A / 255, green: 0x80 / 255, blue: 0x77 / 255))
                }
            } else {
                Button { cart.add(product) } label: {
                    barButton("cart.fill",
                              product.inStock ? L("أضيفي للسلة", "Add to Cart") : L("غير متوفر حالياً", "Out of stock"),
                              product.inStock ? .brandPrimary : Color.textPrimary.opacity(0.12))
                }
                .disabled(!product.inStock)
            }
        }
        .buttonStyle(.plain)
        .padding(16)
        .background(Color.surfaceFill.shadow(.drop(color: .black.opacity(0.12), radius: 8, y: -2)))
    }

    private func barButton(_ icon: String, _ text: String, _ color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
            Text(text).font(.cairo(15, .bold)).lineLimit(1)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(color, in: RoundedRectangle(cornerRadius: 8))
    }
}

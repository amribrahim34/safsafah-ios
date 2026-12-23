import SafsafahCore
import SwiftUI

/// The product page. It covers the header and the bottom bar.
struct ProductScreen: View {
    let id: String
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router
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
        IconButton(systemName: "arrow.backward", label: L("رجوع", "Back"), color: .textPrimary) {
            router.productId = nil
        }
    }

    private func content(_ product: Product) -> some View {
        let isArabic = AppLanguage.current() == .ar
        return VStack(spacing: 0) {
            topBar(product, isArabic)
                .onAppear { app.analytics.track(.viewItem(AnalyticsItem(product))) }

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ProductMediaGallery(media: product.gallery(), label: product.name(isArabic))
                        .id(product.gallery().count)
                    ProductInfoView(product: product).padding(16)
                }
            }

            ProductCartBar(product: product)
        }
    }

    private func topBar(_ product: Product, _ isArabic: Bool) -> some View {
        let favorite = favorites.ids.contains(product.id)
        return HStack(spacing: 0) {
            back
            Text(product.brand(isArabic)).font(.cairo(20, .bold)).foregroundStyle(Color.textPrimary).lineLimit(1)
                .padding(.horizontal, 8)
            Spacer(minLength: 0)
            IconButton(systemName: "square.and.arrow.up", label: L("مشاركة", "Share"), color: .textPrimary) {
                router.shareTarget = ShareTarget(title: product.name(isArabic),
                                                 url: Site.productURL(product.slug(isArabic)))
            }
            IconButton(systemName: favorite ? "heart.fill" : "heart", label: L("المفضلة", "Favorite"),
                       color: favorite ? .heartColor : .textPrimary) {
                favorites.toggle(product)
            }
        }
        .padding(.horizontal, 4)
        .frame(height: 64)
    }
}

import SafsafahCore
import SwiftUI

/// What the home page is made of, top to bottom: the website's order.
private enum Block: Hashable {
    case section(String)
    case newArrivals, quizBanner, categories, concernsBanner, brands, routineBanner, bestSellers
}

private let layout: [Block] = [
    .section("winterMoisturizers"), .newArrivals, .quizBanner, .categories,
    .section("sunscreen"), .section("anua"), .concernsBanner,
    .section("facialCleansers"), .section("toners"), .section("serumsAmpoules"), .brands,
    .section("hairTreatments"), .section("advancedClinicals"), .routineBanner,
    .section("eyeCare"), .section("acneCare"), .section("skincareSets"), .section("bodyMoisturizers"),
    .bestSellers,
]

/// The website's home page for a phone: every product section is a swipeable row.
struct HomeScreen: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router
    @Environment(FavoritesModel.self) private var favorites

    private var home: HomeModel { app.home }
    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
        ChromeScrollView {
            LazyVStack(spacing: 0) {
                if let error = home.error {
                    MessageWithAction(message: error, action: L("إعادة المحاولة", "Retry")) { Task { await home.load() } }
                } else if home.isLoading && home.sections.isEmpty && home.newArrivals.isEmpty {
                    ProgressView().padding(32)
                }
                ForEach(layout, id: \.self) { block($0) }
                // Room for the bottom bar and the gift button.
                Color.clear.frame(height: 24)
            }
        }
        .refreshable { await home.load() }
        .task { await home.loadOnce() }
    }

    @ViewBuilder private func block(_ block: Block) -> some View {
        switch block {
        case .section(let key):
            if let section = home.sections.first(where: { $0.key == key }) {
                ProductRail(title: section.title(isArabic), products: section.products, filters: section.filters)
            }
        case .newArrivals:
            ProductRail(title: L("وصل حديثًا", "New arrivals"), products: home.newArrivals, filters: CatalogFilters())
        case .quizBanner:
            banner("banner_quiz", L("اعرفي المنتجات المناسبة لبشرتك، ابدئي الاختبار",
                                    "Find the right products for your skin, take the quiz")) { router.navigate(.quiz) }
        case .categories:
            if !home.categories.isEmpty {
                VStack(spacing: 0) {
                    SectionHeader(title: L("تسوق حسب الفئة", "Shop by category"), action: L("الكل", "View all")) { app.openCatalog() }
                    CategoryCarousel(categories: home.categories)
                }
                .padding(.bottom, 8)
            }
        case .concernsBanner:
            banner("banner_concerns", L("بشرتكِ فيها مشكلة؟ اكتشفي حل مشكلتكِ",
                                        "Have a skin concern? Find your solution")) { app.openCatalog() }
        case .brands:
            if !home.brands.isEmpty {
                VStack(spacing: 0) {
                    SectionHeader(title: L("تسوق حسب العلامة التجارية", "Shop by brand"), action: L("الكل", "View all")) { app.openCatalog() }
                    BrandCarousel(brands: home.brands)
                }
                .padding(.bottom, 8)
            }
        case .routineBanner:
            banner("banner_routine", L("روتينك الكامل في 3 خطوات، شوفي الروتينات",
                                       "Your complete routine in 3 steps")) { router.navigate(.routines) }
        case .bestSellers:
            // A section the backend adds later still shows up, just before the bestsellers.
            ForEach(home.sections.filter { !layout.contains(.section($0.key)) }, id: \.key) { section in
                ProductRail(title: section.title(isArabic), products: section.products, filters: section.filters)
            }
            ProductRail(title: L("الأكثر مبيعًا", "Bestsellers"), products: home.bestSellers, filters: CatalogFilters())
        }
    }

    /// The art is 1080x1935; fixing the ratio stops the page jumping.
    private func banner(_ image: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(image)
                .resizable()
                .aspectRatio(1080 / 1935, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

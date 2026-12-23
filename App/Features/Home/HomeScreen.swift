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
                    VStack(spacing: 8) {
                        Text(error).font(.cairo(14)).foregroundStyle(Color.textSecondary).multilineTextAlignment(.center)
                        Button(L("إعادة المحاولة", "Retry")) { Task { await home.load() } }
                            .font(.cairo(14, .medium)).buttonStyle(.borderedProminent)
                    }
                    .padding(24)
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
                row(section.title(isArabic), section.products, section.filters)
            }
        case .newArrivals:
            row(L("وصل حديثًا", "New arrivals"), home.newArrivals, CatalogFilters())
        case .quizBanner:
            banner("banner_quiz", L("اعرفي المنتجات المناسبة لبشرتك، ابدئي الاختبار",
                                    "Find the right products for your skin, take the quiz")) { router.navigate(.quiz) }
        case .categories:
            if !home.categories.isEmpty {
                VStack(spacing: 0) {
                    header(L("تسوق حسب الفئة", "Shop by category"), L("الكل", "View all")) { app.openCatalog() }
                    categoryCarousel
                }
                .padding(.bottom, 8)
            }
        case .concernsBanner:
            banner("banner_concerns", L("بشرتكِ فيها مشكلة؟ اكتشفي حل مشكلتكِ",
                                        "Have a skin concern? Find your solution")) { app.openCatalog() }
        case .brands:
            if !home.brands.isEmpty {
                VStack(spacing: 0) {
                    header(L("تسوق حسب العلامة التجارية", "Shop by brand"), L("الكل", "View all")) { app.openCatalog() }
                    brandCarousel
                }
                .padding(.bottom, 8)
            }
        case .routineBanner:
            banner("banner_routine", L("روتينك الكامل في 3 خطوات، شوفي الروتينات",
                                       "Your complete routine in 3 steps")) { router.navigate(.routines) }
        case .bestSellers:
            // A section the backend adds later still shows up, just before the bestsellers.
            ForEach(home.sections.filter { !layout.contains(.section($0.key)) }, id: \.key) { section in
                row(section.title(isArabic), section.products, section.filters)
            }
            row(L("الأكثر مبيعًا", "Bestsellers"), home.bestSellers, CatalogFilters())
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

    private func header(_ title: String, _ action: String, onAction: @escaping () -> Void) -> some View {
        HStack(spacing: 0) {
            Text(title).font(.cairo(16, .extraBold)).foregroundStyle(Color.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: onAction) {
                Text(action).font(.cairo(14, .bold)).foregroundStyle(Color.brandPrimary)
                    .padding(.horizontal, 12).frame(minHeight: 40)
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, 4)
        .padding(.top, 12)
        .padding(.bottom, 4)
    }

    /// A titled row of product cards that swipes sideways, ending in a "View all" card.
    @ViewBuilder private func row(_ title: String, _ products: [Product], _ filters: CatalogFilters) -> some View {
        if !products.isEmpty {
            let actions = app.cardActions
            VStack(spacing: 0) {
                header(title, L("المزيد", "View all")) { app.openCatalog(filters) }
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 12) {
                        ForEach(products) { product in
                            ProductCard(product: product, isFavorite: favorites.ids.contains(product.id),
                                        actions: actions)
                                .frame(width: 168)
                        }
                        viewAll { app.openCatalog(filters) }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 4)
                }
            }
            .padding(.bottom, 16)
            .background(Color.sectionBg)
        }
    }

    private func viewAll(action: @escaping () -> Void) -> some View {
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

    /// Round pictures with the name underneath, as on the website.
    private var categoryCarousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 14) {
                ForEach(home.categories) { category in
                    Button { app.openCatalog(CatalogFilters(categoryIds: [category.id])) } label: {
                        VStack(spacing: 6) {
                            Circle().fill(Color.sectionBg)
                                .overlay {
                                    if !category.imageUrl.isEmpty {
                                        // The art has an English caption baked in; zooming around the icon,
                                        // which sits above the middle, pushes the caption out of the circle.
                                        AsyncImage(url: URL(string: category.imageUrl)) { image in
                                            image.resizable().scaledToFill()
                                        } placeholder: {
                                            Color.clear
                                        }
                                        .scaleEffect(1.65, anchor: UnitPoint(x: 0.5, y: 0.42))
                                    }
                                }
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.dividerLine, lineWidth: 1))
                                .frame(width: 76, height: 76)
                            Text(category.name(isArabic))
                                .font(.cairo(12, .semiBold)).foregroundStyle(Color.ink)
                                .multilineTextAlignment(.center).lineLimit(2)
                        }
                        .frame(width: 80)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }

    private var brandCarousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 10) {
                ForEach(home.brands) { brand in
                    Button { app.openCatalog(CatalogFilters(brandIds: [brand.id])) } label: {
                        Group {
                            if brand.logoUrl.isEmpty {
                                name(brand)
                            } else {
                                AsyncImage(url: URL(string: brand.logoUrl)) { image in
                                    image.resizable().scaledToFit()
                                } placeholder: {
                                    Color.clear
                                }
                                .accessibilityLabel(brand.name(isArabic))
                            }
                        }
                        .padding(12)
                        .frame(width: 120, height: 72)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.dividerLine, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }

    private func name(_ brand: Brand) -> some View {
        Text(brand.name(isArabic)).font(.cairo(14, .semiBold)).foregroundStyle(Color.textPrimary)
            .multilineTextAlignment(.center).lineLimit(2)
    }
}

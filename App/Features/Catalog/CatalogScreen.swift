import SafsafahCore
import SwiftUI

struct CatalogScreen: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router
    @Environment(FavoritesModel.self) private var favorites
    @State private var showFilters = false
    @FocusState private var searching: Bool

    private var model: CatalogModel { app.catalog }

    var body: some View {
        ScrollViewReader { proxy in
            ChromeScrollView {
                VStack(spacing: 12) {
                    header.id("top")
                    results
                }
                // Room so the chat button never covers the last cards' buttons.
                .padding(.bottom, 88)
            }
            .background(Color.sectionBg)
            .onChange(of: model.filters) { proxy.scrollTo("top", anchor: .top) }
            .onChange(of: model.search) { proxy.scrollTo("top", anchor: .top) }
            .onChange(of: model.focusSearch, initial: true) {
                guard model.focusSearch else { return }
                proxy.scrollTo("top", anchor: .top)
                model.focusSearch = false
                // The field may only now be on screen.
                Task { @MainActor in searching = true }
            }
        }
        .task { await model.appear() }
        .sheet(isPresented: $showFilters) {
            FilterSheet(options: model.options, applied: model.filters, isLoggedIn: app.session.isLoggedIn) {
                model.apply($0)
            }
            .presentationDetents([.fraction(0.92)])
        }
    }

    private var header: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(Color.brandPrimary)
                TextField(L("ابحث عن منتج أو ماركة", "Search products or brands"),
                          text: Binding(get: { model.search }, set: { model.setSearch($0) }))
                    .font(.cairo(14))
                    .focused($searching)
                    .submitLabel(.search)
                if !model.search.isEmpty {
                    Button {
                        model.setSearch("")
                        searching = false
                    } label: {
                        Image(systemName: "xmark").foregroundStyle(Color.textSecondary)
                    }
                    .accessibilityLabel(L("مسح البحث", "Clear search"))
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 52)
            .overlay(Capsule().stroke(searching ? Color.brandPrimary : Color.dividerLine, lineWidth: searching ? 2 : 1))
            .padding(.horizontal, 16)

            HStack(spacing: 8) {
                Button {
                    searching = false
                    showFilters = true
                } label: {
                    Text(L("تصفية", "Filters") + (model.filters.count > 0 ? " (\(model.filters.count))" : ""))
                        .font(.cairo(14, .bold)).foregroundStyle(.white)
                        .padding(.horizontal, 24).frame(height: 44)
                        .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: 12))
                }
                Button { router.navigate(.quiz) } label: {
                    Text(L("اختبار البشرة", "Skin quiz"))
                        .font(.cairo(14, .medium)).foregroundStyle(Color.brandPrimary)
                        .padding(.horizontal, 24).frame(height: 44)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.dividerLine, lineWidth: 1))
                }
                Spacer(minLength: 0)
                if !model.isLoading && model.error == nil {
                    Text(L("\(model.total) منتج", "\(model.total) products"))
                        .font(.cairo(12, .medium)).foregroundStyle(Color.textSecondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 4)

            pills
        }
        .padding(.vertical, 8)
        .background(Color.surfaceFill)
        .shadow(color: .black.opacity(0.06), radius: 1, y: 1)
    }

    @ViewBuilder private var pills: some View {
        let applied = filterPills(model.filters, model.options)
        if !applied.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(applied) { pill in
                        Button { model.apply(pill.without) } label: {
                            HStack(spacing: 6) {
                                Text(pill.label).font(.cairo(14, .medium))
                                Image(systemName: "xmark").font(.system(size: 10, weight: .bold))
                                    .accessibilityLabel(L("إزالة", "Remove"))
                            }
                            .foregroundStyle(Color.ink)
                            .padding(.horizontal, 12).frame(height: 32)
                            .background(Color.primaryLight, in: RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    Button { model.apply(CatalogFilters()) } label: {
                        Text(L("مسح الكل", "Clear all")).font(.cairo(14, .bold))
                            .foregroundStyle(Color.brandPrimary).padding(.horizontal, 8)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 4)
            }
        }
    }

    @ViewBuilder private var results: some View {
        if model.isLoading {
            ProgressView().padding(48)
        } else if model.products.isEmpty {
            VStack(spacing: 12) {
                Text(model.error ?? L("لا توجد منتجات بهذا البحث أو الفلاتر.", "No products match."))
                    .font(.cairo(14)).foregroundStyle(Color.textSecondary).multilineTextAlignment(.center)
                Button(model.error != nil ? L("إعادة المحاولة", "Retry")
                                          : L("مسح البحث والفلاتر", "Clear search and filters")) {
                    if model.error != nil { model.load() } else { model.clearAll() }
                }
                .font(.cairo(14, .medium)).buttonStyle(.borderedProminent)
            }
            .padding(32)
        } else {
            let actions = app.cardActions
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12, alignment: .top), GridItem(.flexible(), alignment: .top)],
                      spacing: 12) {
                ForEach(model.products) { product in
                    ProductCard(product: product, isFavorite: favorites.ids.contains(product.id), actions: actions)
                        .onAppear { if product.id == model.products.last?.id { model.loadMore() } }
                }
            }
            .padding(.horizontal, 12)
            if model.isLoadingMore { ProgressView().padding(8) }
        }
    }
}

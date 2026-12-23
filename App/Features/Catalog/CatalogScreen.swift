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
                    CatalogHeader(searching: $searching) { showFilters = true }
                        .id("top")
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
            FilterSheet(options: model.options, applied: model.filters, isLoggedIn: app.user != nil) {
                model.apply($0)
            }
            .presentationDetents([.fraction(0.92)])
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

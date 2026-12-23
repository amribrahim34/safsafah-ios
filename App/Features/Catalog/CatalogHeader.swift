import SafsafahCore
import SwiftUI

/// The search field, the filter buttons and the applied filters.
struct CatalogHeader: View {
    let searching: FocusState<Bool>.Binding
    let onShowFilters: () -> Void
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router

    private var model: CatalogModel { app.catalog }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(Color.brandPrimary)
                TextField(L("ابحث عن منتج أو ماركة", "Search products or brands"),
                          text: Binding(get: { model.search }, set: { model.setSearch($0) }))
                    .font(.cairo(14))
                    .focused(searching)
                    .submitLabel(.search)
                if !model.search.isEmpty {
                    Button {
                        model.setSearch("")
                        searching.wrappedValue = false
                    } label: {
                        Image(systemName: "xmark").foregroundStyle(Color.textSecondary)
                    }
                    .accessibilityLabel(L("مسح البحث", "Clear search"))
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 52)
            .overlay(Capsule().stroke(searching.wrappedValue ? Color.brandPrimary : Color.dividerLine,
                                      lineWidth: searching.wrappedValue ? 2 : 1))
            .padding(.horizontal, 16)

            HStack(spacing: 8) {
                Button {
                    searching.wrappedValue = false
                    onShowFilters()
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
}

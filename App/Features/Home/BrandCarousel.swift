import SafsafahCore
import SwiftUI

struct BrandCarousel: View {
    let brands: [Brand]
    @Environment(AppModel.self) private var app

    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 10) {
                ForEach(brands) { brand in
                    Button { app.openCatalog(CatalogFilters(brandIds: [brand.id])) } label: {
                        Group {
                            if brand.logoUrl.isEmpty {
                                name(brand)
                            } else {
                                RemoteImage(url: brand.logoUrl)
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

import SafsafahCore
import SwiftUI

struct CategoryCarousel: View {
    let categories: [SafsafahCore.Category]
    @Environment(AppModel.self) private var app

    private var isArabic: Bool { AppLanguage.current() == .ar }

    /// Round pictures with the name underneath, as on the website.
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 14) {
                ForEach(categories) { category in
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
}

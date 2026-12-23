import SafsafahCore
import SwiftUI

/// Name, price, suitability, description and ingredients.
struct ProductInfoView: View {
    let product: Product

    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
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
}

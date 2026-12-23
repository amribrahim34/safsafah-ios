import Foundation

public struct ProductDTO: Decodable {
    public let id: Int
    var nameAr, nameEn, slugAr, slugEn, descriptionAr, descriptionEn: String?
    var categories: [CategoryDTO]?
    var brand: BrandDTO?
    var activeIngredients, skinTypes, skinConcerns, hairTypes, hairConcerns: [NamedRefDTO]?
    var productType: String?
    var brandId: Int?
    var price, originalPrice, discountPercentage, finalPrice, rating: Num?
    var inStock, isInWishlist, isRecommended: Bool?
    var image, sku: String?
    var ratingCount: Int?
    var images: [String?]?
    var media: [ProductMediaDTO]?
    var video_url: String?

    public func toModel() -> Product {
        let effective = finalPrice?.value ?? price?.value ?? 0
        let categories = categories ?? []
        func joined(_ refs: [NamedRefDTO]?, _ name: (NamedRefDTO) -> String?) -> String {
            (refs ?? []).map { name($0) ?? "" }.joined(separator: " · ")
        }
        return Product(
            id: String(id),
            nameAr: nameAr ?? "",
            nameEn: nameEn ?? "",
            brandAr: brand?.nameAr ?? "",
            brandEn: brand?.nameEn ?? "",
            categoryAr: categories.first?.nameAr ?? "",
            categoryEn: categories.first?.nameEn ?? "",
            price: effective,
            rating: rating?.value ?? 0,
            reviewsCount: ratingCount ?? 0,
            skinTypeAr: joined(skinTypes, \.nameAr),
            skinTypeEn: joined(skinTypes, \.nameEn),
            skinConcernAr: joined(skinConcerns, \.nameAr),
            skinConcernEn: joined(skinConcerns, \.nameEn),
            imageUrl: image ?? "",
            descriptionAr: stripHTML(descriptionAr),
            descriptionEn: stripHTML(descriptionEn),
            ingredients: (activeIngredients ?? []).compactMap { $0.nameEn ?? $0.nameAr },
            brandId: brandId ?? brand?.id,
            categoryIds: categories.map(\.id),
            originalPrice: originalPrice?.value ?? effective,
            discountPercentage: discountPercentage.map { Int($0.value.rounded()) },
            isRecommended: isRecommended ?? false,
            isInWishlist: isInWishlist ?? false,
            inStock: inStock ?? true,
            productType: productType,
            hairTypeAr: joined(hairTypes, \.nameAr),
            hairTypeEn: joined(hairTypes, \.nameEn),
            hairConcernAr: joined(hairConcerns, \.nameAr),
            hairConcernEn: joined(hairConcerns, \.nameEn),
            media: toMedia(),
            slugAr: slugAr ?? "",
            slugEn: slugEn ?? ""
        )
    }

    /// Same order of preference as the website: media, then images, then image.
    private func toMedia() -> [ProductMedia] {
        var base = (media ?? []).compactMap { item -> ProductMedia? in
            guard let url = item.url?.nonBlank else { return nil }
            return ProductMedia(
                type: item.type == "video" ? ProductMedia.video : ProductMedia.image,
                url: url,
                thumbnail: item.thumbnail?.nonBlank
            )
        }
        if base.isEmpty {
            base = (images ?? []).compactMap { $0?.nonBlank }.map { ProductMedia(type: ProductMedia.image, url: $0) }
        }
        if base.isEmpty, let url = image?.nonBlank {
            base = [ProductMedia(type: ProductMedia.image, url: url)]
        }
        guard let video = video_url?.nonBlank, !base.contains(where: { $0.url == video }) else { return base }
        let youTube = #"^(https?:)?//(www\.|m\.)?(youtube\.com|youtu\.be|youtube-nocookie\.com)/"#
        let isYouTube = video.range(of: youTube, options: [.regularExpression, .caseInsensitive]) != nil
        return base + [ProductMedia(type: isYouTube ? ProductMedia.youtube : ProductMedia.video, url: video)]
    }
}

public struct ProductMediaDTO: Decodable {
    var type, url, thumbnail: String?
}

public struct CategoryDTO: Decodable {
    public let id: Int
    var nameAr, nameEn, image: String?
    var children: [CategoryDTO]?

    public func toModel() -> Category {
        Category(id: id, nameAr: nameAr ?? "", nameEn: nameEn ?? "", imageUrl: image ?? "",
                 children: (children ?? []).map { $0.toModel() })
    }
}

public struct BrandDTO: Decodable {
    public let id: Int
    var nameAr, nameEn, logo: String?

    public func toModel() -> Brand {
        Brand(id: id, nameAr: nameAr ?? "", nameEn: nameEn ?? "", logoUrl: logo ?? "")
    }
}

/// Id + name with camelCase keys (App-namespace resources).
public struct NamedRefDTO: Decodable {
    public let id: Int
    var nameAr, nameEn: String?

    public func toModel() -> FilterOption { FilterOption(id: id, nameAr: nameAr ?? "", nameEn: nameEn ?? "") }
}

/// Skin type / concern options: the Admin resources use snake_case names.
public struct SkinAttributeDTO: Decodable {
    public let id: Int
    var name_ar, name_en: String?

    public func toModel() -> FilterOption { FilterOption(id: id, nameAr: name_ar ?? "", nameEn: name_en ?? "") }
}

public struct SettingsDTO: Decodable {
    var facebook, instagram, tiktok, whatsApp, email, mobile: String?

    public func toModel() -> AppSettings {
        AppSettings(facebook: facebook, instagram: instagram, tiktok: tiktok,
                    whatsApp: whatsApp, email: email, mobile: mobile)
    }
}

public struct HomeSectionDTO: Decodable {
    var key, titleAr, titleEn: String?
    var categoryIds, brandIds: [Int]?
    var products: [ProductDTO]?

    public func toModel() -> HomeSection {
        HomeSection(key: key ?? "", titleAr: titleAr ?? "", titleEn: titleEn ?? "",
                    categoryIds: Set(categoryIds ?? []), brandIds: Set(brandIds ?? []),
                    products: (products ?? []).map { $0.toModel() })
    }
}

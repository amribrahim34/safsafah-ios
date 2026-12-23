import Foundation

public struct Product: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public var nameAr, nameEn, brandAr, brandEn, categoryAr, categoryEn: String
    public var price, rating: Double
    public var reviewsCount: Int
    public var skinTypeAr, skinTypeEn, skinConcernAr, skinConcernEn: String
    public var imageUrl, descriptionAr, descriptionEn: String
    public var ingredients: [String]
    public var brandId: Int?
    public var categoryIds: [Int]
    public var originalPrice: Double
    public var discountPercentage: Int?
    public var isRecommended, isInWishlist, inStock: Bool
    /// "skin" | "hair" | "body"; nil on older API responses.
    public var productType: String?
    public var hairTypeAr, hairTypeEn, hairConcernAr, hairConcernEn: String
    /// All gallery items in display order; may be empty on old responses.
    public var media: [ProductMedia]
    /// The website's address for the product page; empty on older API responses.
    public var slugAr, slugEn: String

    public init(
        id: String, nameAr: String = "", nameEn: String = "", brandAr: String = "", brandEn: String = "",
        categoryAr: String = "", categoryEn: String = "", price: Double = 0, rating: Double = 0,
        reviewsCount: Int = 0, skinTypeAr: String = "", skinTypeEn: String = "", skinConcernAr: String = "",
        skinConcernEn: String = "", imageUrl: String = "", descriptionAr: String = "", descriptionEn: String = "",
        ingredients: [String] = [], brandId: Int? = nil, categoryIds: [Int] = [], originalPrice: Double? = nil,
        discountPercentage: Int? = nil, isRecommended: Bool = false, isInWishlist: Bool = false,
        inStock: Bool = true, productType: String? = nil, hairTypeAr: String = "", hairTypeEn: String = "",
        hairConcernAr: String = "", hairConcernEn: String = "", media: [ProductMedia] = [],
        slugAr: String = "", slugEn: String = ""
    ) {
        self.id = id
        self.nameAr = nameAr
        self.nameEn = nameEn
        self.brandAr = brandAr
        self.brandEn = brandEn
        self.categoryAr = categoryAr
        self.categoryEn = categoryEn
        self.price = price
        self.rating = rating
        self.reviewsCount = reviewsCount
        self.skinTypeAr = skinTypeAr
        self.skinTypeEn = skinTypeEn
        self.skinConcernAr = skinConcernAr
        self.skinConcernEn = skinConcernEn
        self.imageUrl = imageUrl
        self.descriptionAr = descriptionAr
        self.descriptionEn = descriptionEn
        self.ingredients = ingredients
        self.brandId = brandId
        self.categoryIds = categoryIds
        self.originalPrice = originalPrice ?? price
        self.discountPercentage = discountPercentage
        self.isRecommended = isRecommended
        self.isInWishlist = isInWishlist
        self.inStock = inStock
        self.productType = productType
        self.hairTypeAr = hairTypeAr
        self.hairTypeEn = hairTypeEn
        self.hairConcernAr = hairConcernAr
        self.hairConcernEn = hairConcernEn
        self.media = media
        self.slugAr = slugAr
        self.slugEn = slugEn
    }

    /// `media`, or the main image when the API sent none.
    public func gallery() -> [ProductMedia] {
        if !media.isEmpty { return media }
        return imageUrl.isBlank ? [] : [ProductMedia(type: ProductMedia.image, url: imageUrl)]
    }

    public func name(_ isArabic: Bool) -> String { isArabic ? nameAr : nameEn }
    public func brand(_ isArabic: Bool) -> String { isArabic ? brandAr : brandEn }
    public func category(_ isArabic: Bool) -> String { isArabic ? categoryAr : categoryEn }
    public func skinType(_ isArabic: Bool) -> String { isArabic ? skinTypeAr : skinTypeEn }
    public func skinConcern(_ isArabic: Bool) -> String { isArabic ? skinConcernAr : skinConcernEn }
    public func hairType(_ isArabic: Bool) -> String { isArabic ? hairTypeAr : hairTypeEn }
    public func hairConcern(_ isArabic: Bool) -> String { isArabic ? hairConcernAr : hairConcernEn }
    public func description(_ isArabic: Bool) -> String { isArabic ? descriptionAr : descriptionEn }

    /// The slug in the shopper's language, or the other one, or the id when the API sent none.
    public func slug(_ isArabic: Bool) -> String {
        let first = isArabic ? slugAr : slugEn
        let slug = first.isBlank ? (isArabic ? slugEn : slugAr) : first
        return slug.isBlank ? id : slug
    }

    public var hasDiscount: Bool { originalPrice > price }
}

/// One gallery item: an image, a direct video file, or a YouTube link.
public struct ProductMedia: Codable, Equatable, Sendable {
    public static let image = "image"
    public static let video = "video"
    public static let youtube = "youtube"

    public let type: String
    public let url: String
    public let thumbnail: String?

    public init(type: String, url: String, thumbnail: String? = nil) {
        self.type = type
        self.url = url
        self.thumbnail = thumbnail
    }

    public var isImage: Bool { type == Self.image }
    public var isVideo: Bool { type == Self.video }
    public var isYouTube: Bool { type == Self.youtube }
}

public struct Brand: Codable, Equatable, Identifiable, Sendable {
    public let id: Int
    public let nameAr, nameEn, logoUrl: String
    public func name(_ isArabic: Bool) -> String { isArabic ? nameAr : nameEn }
}

public struct Category: Codable, Equatable, Identifiable, Sendable {
    public let id: Int
    public let nameAr, nameEn, imageUrl: String
    public var children: [Category] = []
    public func name(_ isArabic: Bool) -> String { isArabic ? nameAr : nameEn }
}

/// Id + bilingual name (skin types, concerns, hair types, ingredients).
public struct FilterOption: Codable, Equatable, Identifiable, Sendable {
    public let id: Int
    public let nameAr, nameEn: String
    public func name(_ isArabic: Bool) -> String { isArabic ? nameAr : nameEn }
}

public struct FilterOptions: Codable, Equatable, Sendable {
    public var categories: [Category] = []
    public var brands: [Brand] = []
    public var skinTypes: [FilterOption] = []
    public var skinConcerns: [FilterOption] = []
    /// Empty until the backend's hair migration has run.
    public var hairTypes: [FilterOption] = []
    public var hairConcerns: [FilterOption] = []
    public var activeIngredients: [FilterOption] = []
    public init() {}
}

public struct AppSettings: Codable, Equatable, Sendable {
    public var facebook, instagram, tiktok, whatsApp, email, mobile: String?
}

/// A curated home row, as `GET home/sections` serves it.
public struct HomeSection: Equatable, Sendable {
    public let key, titleAr, titleEn: String
    public let categoryIds, brandIds: Set<Int>
    public let products: [Product]
    public func title(_ isArabic: Bool) -> String { isArabic ? titleAr : titleEn }
    /// The catalog filters behind "View all".
    public var filters: CatalogFilters { CatalogFilters(categoryIds: categoryIds, brandIds: brandIds) }
}

public struct ProductQuery: Equatable, Sendable {
    public var page = 1
    public var limit = 12
    public var searchQuery: String?
    public var categoryIds: [Int] = []
    public var brandIds: [Int] = []
    public var skinTypeIds: [Int] = []
    public var skinConcernIds: [Int] = []
    public var activeIngredientIds: [Int] = []
    public var minPrice: Double?
    public var maxPrice: Double?
    public var recommended = false
    public var onSale = false
    public init() {}
}

/// What the shopper picked in the filter sheet.
public struct CatalogFilters: Equatable, Sendable {
    public var categoryIds, brandIds, skinTypeIds, concernIds: Set<Int>
    public var minPrice, maxPrice: Int?
    public var onSale, recommended: Bool

    public init(
        categoryIds: Set<Int> = [], brandIds: Set<Int> = [], skinTypeIds: Set<Int> = [],
        concernIds: Set<Int> = [], minPrice: Int? = nil, maxPrice: Int? = nil,
        onSale: Bool = false, recommended: Bool = false
    ) {
        self.categoryIds = categoryIds
        self.brandIds = brandIds
        self.skinTypeIds = skinTypeIds
        self.concernIds = concernIds
        self.minPrice = minPrice
        self.maxPrice = maxPrice
        self.onSale = onSale
        self.recommended = recommended
    }

    public var count: Int {
        categoryIds.count + brandIds.count + skinTypeIds.count + concernIds.count
            + [minPrice != nil || maxPrice != nil, onSale, recommended].filter { $0 }.count
    }

    public func toQuery(page: Int, limit: Int, search: String?) -> ProductQuery {
        var query = ProductQuery()
        query.page = page
        query.limit = limit
        query.searchQuery = search
        query.categoryIds = Array(categoryIds)
        query.brandIds = Array(brandIds)
        query.skinTypeIds = Array(skinTypeIds)
        query.skinConcernIds = Array(concernIds)
        query.minPrice = minPrice.map(Double.init)
        query.maxPrice = maxPrice.map(Double.init)
        query.recommended = recommended
        query.onSale = onSale
        return query
    }
}

public struct ProductPage: Equatable, Sendable {
    public let products: [Product]
    public let currentPage: Int
    public let hasNextPage: Bool
    public var total = 0
    public init(products: [Product], currentPage: Int, hasNextPage: Bool, total: Int = 0) {
        self.products = products
        self.currentPage = currentPage
        self.hasNextPage = hasNextPage
        self.total = total
    }
}

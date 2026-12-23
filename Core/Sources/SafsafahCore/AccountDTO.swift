import Foundation

public struct LoginRequestDTO: Encodable {
    public let email, mobile: String?
    public let password: String
    public init(email: String? = nil, mobile: String? = nil, password: String) {
        self.email = email
        self.mobile = mobile
        self.password = password
    }
}

public struct RegisterRequestDTO: Encodable {
    public let name, email, phone, password: String
    public init(name: String, email: String, phone: String, password: String) {
        self.name = name
        self.email = email
        self.phone = phone
        self.password = password
    }
}

public struct AuthResponseDTO: Decodable {
    public let token: String?
    public let user: AuthUserDTO?
}

public struct AuthUserDTO: Decodable {
    public let id: Int
    var name, email, mobile: String?
    var points: Int?

    public func toModel() -> AuthUser {
        AuthUser(id: id, name: name ?? "", email: email ?? "", mobile: mobile ?? "", points: points ?? 0)
    }
}

/// Nil hair fields are left out, so the backend keeps the saved hair answers.
public struct StoreBeautyProfileDTO: Encodable {
    public let skinTypeId: Int
    public let skinConcernIds: [Int]
    public let hairTypeId: Int?
    public let hairConcernIds: [Int]?
    public let allergies: String?
    public let preferredIngredientIds, avoidedIngredientIds: [Int]
    public init(
        skinTypeId: Int, skinConcernIds: [Int] = [], hairTypeId: Int? = nil, hairConcernIds: [Int]? = nil,
        allergies: String? = nil, preferredIngredientIds: [Int] = [], avoidedIngredientIds: [Int] = []
    ) {
        self.skinTypeId = skinTypeId
        self.skinConcernIds = skinConcernIds
        self.hairTypeId = hairTypeId
        self.hairConcernIds = hairConcernIds
        self.allergies = allergies
        self.preferredIngredientIds = preferredIngredientIds
        self.avoidedIngredientIds = avoidedIngredientIds
    }
}

public struct BeautyProfileDTO: Decodable {
    public let id: Int
    public let userId: Int?
    public let skinType: NamedRefDTO?
    public let skinConcerns: [NamedRefDTO]?
    public let hairType: NamedRefDTO?
    public let hairConcerns: [NamedRefDTO]?
    public let allergies: String?
    public let preferredIngredients, avoidedIngredients: [NamedRefDTO]?
}

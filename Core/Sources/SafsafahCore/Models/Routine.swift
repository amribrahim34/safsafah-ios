import Foundation

public enum RoutinePeriod: Sendable { case am, pm, both }
public enum RoutineFrequency: Sendable { case daily, everyOtherDay, timesPerWeek, weekly, asNeeded }

/// The text in the shopper's language, or the other one when that is empty.
public func pickText(_ isArabic: Bool, _ ar: String?, _ en: String?) -> String {
    let primary = (isArabic ? ar : en)?.trimmed ?? ""
    let secondary = (isArabic ? en : ar)?.trimmed ?? ""
    return primary.isEmpty ? secondary : primary
}

/// A skin type or concern a routine is made for.
public struct RoutineAttribute: Equatable, Identifiable, Sendable {
    public let id: Int
    public let nameAr, nameEn: String
    public func name(_ isArabic: Bool) -> String { pickText(isArabic, nameAr, nameEn) }
}

/// A routine as a card in a list.
public struct RoutineSummary: Equatable, Identifiable, Sendable {
    public static let targetSkin = "skin"
    public static let targetHair = "hair"

    public let id: Int
    public let nameAr, nameEn, slugAr, slugEn: String
    /// "skin" or "hair".
    public let target: String
    public let introAr, introEn, resultsAr, resultsEn: String
    public var stepsCount: Int
    public let totalPrice: Double
    public let previewImages: [String]
    public let skinTypes, skinConcerns: [RoutineAttribute]

    public func name(_ isArabic: Bool) -> String { pickText(isArabic, nameAr, nameEn) }
    public func intro(_ isArabic: Bool) -> String { pickText(isArabic, introAr, introEn) }
    public func results(_ isArabic: Bool) -> String { pickText(isArabic, resultsAr, resultsEn) }
    /// Empty when the routine has no page.
    public func slug(_ isArabic: Bool) -> String { pickText(isArabic, slugAr, slugEn) }
    public var isHair: Bool { target == Self.targetHair }
}

public struct RoutineFaq: Equatable, Sendable {
    public let question, answer: String
}

/// One step: a product and how to use it.
public struct RoutineStep: Equatable, Sendable {
    public let position: Int
    public let labelAr, labelEn: String
    public let period: RoutinePeriod
    public let frequency: RoutineFrequency
    public let timesPerWeek: Int?
    public let amountAr, amountEn, instructionsAr, instructionsEn: String
    public let waitMinutes: Int?
    public let warningAr, warningEn: String
    public let isOptional: Bool
    public let product: Product

    public func label(_ isArabic: Bool) -> String { pickText(isArabic, labelAr, labelEn) }
    public func amount(_ isArabic: Bool) -> String { pickText(isArabic, amountAr, amountEn) }
    public func instructions(_ isArabic: Bool) -> String { pickText(isArabic, instructionsAr, instructionsEn) }
    public func warning(_ isArabic: Bool) -> String { pickText(isArabic, warningAr, warningEn) }
}

public struct RoutineDetail: Equatable, Sendable {
    public let summary: RoutineSummary
    public let dosAr, dosEn, dontsAr, dontsEn: [String]
    public let faqsAr, faqsEn: [RoutineFaq]
    public let steps: [RoutineStep]

    public func dos(_ isArabic: Bool) -> [String] { pick(isArabic, dosAr, dosEn) }
    public func donts(_ isArabic: Bool) -> [String] { pick(isArabic, dontsAr, dontsEn) }
    public func faqs(_ isArabic: Bool) -> [RoutineFaq] { pick(isArabic, faqsAr, faqsEn) }
    /// What the routine costs today: each product once.
    public var total: Double { routineTotal(steps) }
    public var schedule: RoutineSchedule { groupSteps(steps) }

    private func pick<T>(_ isArabic: Bool, _ ar: [T], _ en: [T]) -> [T] {
        let primary = isArabic ? ar : en
        return primary.isEmpty ? (isArabic ? en : ar) : primary
    }
}

public struct RoutineSchedule: Equatable, Sendable {
    /// Daily steps for the morning ("am" and "both").
    public let morning: [RoutineStep]
    /// Daily steps for the evening ("pm" and "both").
    public let evening: [RoutineStep]
    /// Everything that is not daily.
    public let extras: [RoutineStep]
}

/// A step used morning and evening appears in both lists.
public func groupSteps(_ steps: [RoutineStep]) -> RoutineSchedule {
    // Ties keep the server's order.
    let sorted = steps.enumerated()
        .sorted { ($0.element.position, $0.offset) < ($1.element.position, $1.offset) }
        .map(\.element)
    return RoutineSchedule(
        morning: sorted.filter { $0.frequency == .daily && $0.period != .pm },
        evening: sorted.filter { $0.frequency == .daily && $0.period != .am },
        extras: sorted.filter { $0.frequency != .daily }
    )
}

/// One step per distinct product, in order; the first use wins.
public func uniqueProductSteps(_ steps: [RoutineStep]) -> [RoutineStep] {
    var seen = Set<String>()
    return steps.filter { seen.insert($0.product.id).inserted }
}

public func routineTotal(_ steps: [RoutineStep]) -> Double {
    uniqueProductSteps(steps).reduce(0) { $0 + $1.product.price }
}

/// What "add the whole routine" buys, and the products left out for being out of stock.
public func purchasableProducts(_ steps: [RoutineStep]) -> (inStock: [Product], outOfStock: [Product]) {
    let products = uniqueProductSteps(steps).map(\.product)
    return (products.filter(\.inStock), products.filter { !$0.inStock })
}

/// "Routine added", with what was already there or left out.
public func routineAddedMessage(added: Int, alreadyThere: Int, soldOut: Int) -> String {
    var extra: [String] = []
    if alreadyThere > 0 { extra.append(L("\(alreadyThere) كانت في السلة", "\(alreadyThere) already in your cart")) }
    if soldOut > 0 { extra.append(L("\(soldOut) غير متوفرة", "\(soldOut) out of stock")) }
    let head = added > 0
        ? L("تمت إضافة \(added) منتجات من الروتين إلى السلة",
            "\(added) routine \(added == 1 ? "product" : "products") added to your cart")
        : L("منتجات الروتين في سلتك بالفعل", "The routine's products are already in your cart")
    return extra.isEmpty || added == 0 ? head : "\(head) (\(extra.joined(separator: L("، ", ", "))))"
}

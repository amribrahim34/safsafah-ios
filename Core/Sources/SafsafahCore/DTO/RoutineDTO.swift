import Foundation

public struct RoutineAttributeDTO: Decodable {
    public let id: Int
    var nameAr, nameEn: String?

    public func toModel() -> RoutineAttribute { RoutineAttribute(id: id, nameAr: nameAr ?? "", nameEn: nameEn ?? "") }
}

public struct RoutineFaqDTO: Decodable {
    var question, answer: String?
}

public struct RoutineStepDTO: Decodable {
    var position, timesPerWeek, waitMinutes: Int?
    var stepLabelEn, stepLabelAr, period, frequency: String?
    var amountEn, amountAr, instructionsEn, instructionsAr, warningEn, warningAr: String?
    var isOptional: Bool?
    var product: ProductDTO?

    /// Nil when the step has no product.
    public func toModel() -> RoutineStep? {
        guard let product = product?.toModel() else { return nil }
        let period: RoutinePeriod = switch self.period {
        case "am": .am
        case "pm": .pm
        default: .both
        }
        let frequency: RoutineFrequency = switch self.frequency {
        case "every_other_day": .everyOtherDay
        case "times_per_week": .timesPerWeek
        case "weekly": .weekly
        case "as_needed": .asNeeded
        default: .daily
        }
        return RoutineStep(
            position: position ?? 0, labelAr: stepLabelAr ?? "", labelEn: stepLabelEn ?? "",
            period: period, frequency: frequency, timesPerWeek: timesPerWeek,
            amountAr: amountAr ?? "", amountEn: amountEn ?? "",
            instructionsAr: instructionsAr ?? "", instructionsEn: instructionsEn ?? "",
            waitMinutes: waitMinutes.flatMap { $0 > 0 ? $0 : nil },
            warningAr: warningAr ?? "", warningEn: warningEn ?? "",
            isOptional: isOptional ?? false, product: product
        )
    }
}

/// `GET routines` items, and the whole `GET routines/{slug}` answer.
public struct RoutineDTO: Decodable {
    public let id: Int
    var nameEn, nameAr, slugEn, slugAr, target: String?
    var heroIntroEn, heroIntroAr, expectedResultsEn, expectedResultsAr: String?
    var stepsCount: Int?
    var totalPrice: Num?
    var previewImages: [String?]?
    var skinTypes, skinConcerns: [RoutineAttributeDTO]?
    // Detail response only.
    var dosEn, dosAr, dontsEn, dontsAr: [String?]?
    var faqsEn, faqsAr: [RoutineFaqDTO]?
    var steps: [RoutineStepDTO]?

    public func toSummary() -> RoutineSummary {
        RoutineSummary(
            id: id, nameAr: nameAr ?? "", nameEn: nameEn ?? "", slugAr: slugAr ?? "", slugEn: slugEn ?? "",
            target: target == RoutineSummary.targetHair ? RoutineSummary.targetHair : RoutineSummary.targetSkin,
            introAr: heroIntroAr ?? "", introEn: heroIntroEn ?? "",
            resultsAr: expectedResultsAr ?? "", resultsEn: expectedResultsEn ?? "",
            stepsCount: stepsCount ?? 0, totalPrice: totalPrice?.value ?? 0,
            previewImages: (previewImages ?? []).compactMap { $0 }.filter { !$0.isBlank },
            skinTypes: (skinTypes ?? []).map { $0.toModel() },
            skinConcerns: (skinConcerns ?? []).map { $0.toModel() }
        )
    }

    public func toDetail() -> RoutineDetail {
        let steps = (self.steps ?? []).compactMap { $0.toModel() }
        var summary = toSummary()
        summary.stepsCount = steps.count
        func clean(_ list: [String?]?) -> [String] { (list ?? []).compactMap { $0?.nonBlank } }
        func faqs(_ list: [RoutineFaqDTO]?) -> [RoutineFaq] {
            (list ?? []).compactMap {
                guard let q = $0.question?.nonBlank, let a = $0.answer?.nonBlank else { return nil }
                return RoutineFaq(question: q, answer: a)
            }
        }
        return RoutineDetail(
            summary: summary,
            dosAr: clean(dosAr), dosEn: clean(dosEn), dontsAr: clean(dontsAr), dontsEn: clean(dontsEn),
            faqsAr: faqs(faqsAr), faqsEn: faqs(faqsEn), steps: steps
        )
    }
}

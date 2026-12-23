import SafsafahCore
import SwiftUI

/// What the routine is, who it is for and what it costs.
struct RoutineHero: View {
    let routine: RoutineDetail

    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
        let summary = routine.summary
        let intro = summary.intro(isArabic)
        let results = summary.results(isArabic)
        VStack(alignment: .leading, spacing: 0) {
            Pill(text: summary.isHair ? L("روتين للشعر", "Hair routine") : L("روتين للبشرة", "Skin routine"),
                 background: .white)
            Text(summary.name(isArabic)).font(.cairo(24, .extraBold)).foregroundStyle(Color.ink).padding(.top, 10)
            if !intro.isEmpty {
                Text(intro).font(.cairo(16)).foregroundStyle(Color.textPrimary.opacity(0.8)).padding(.top, 6)
            }
            if !summary.skinTypes.isEmpty {
                attributes(L("مناسب لـ", "Made for"), summary.skinTypes).padding(.top, 12)
            }
            if !summary.skinConcerns.isEmpty {
                attributes(L("يعالج", "Targets"), summary.skinConcerns).padding(.top, 8)
            }
            HStack(spacing: 10) {
                stat(L("الخطوات", "Steps"), "\(routine.steps.count)")
                stat(L("الإجمالي", "Total"), formatPrice(routine.total))
            }
            .padding(.top, 14)
            if !results.isEmpty { stat(L("النتائج المتوقعة", "Expected results"), results).padding(.top, 10) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color.sand, in: RoundedRectangle(cornerRadius: 24))
        .padding(.horizontal, 16)
    }

    private func attributes(_ label: String, _ values: [RoutineAttribute]) -> some View {
        FlowLayout {
            Text(label).font(.cairo(14, .bold)).foregroundStyle(Color.textSecondary)
            ForEach(values) { Pill(text: $0.name(isArabic), background: .white) }
        }
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label).font(.cairo(11)).foregroundStyle(Color.textSecondary)
            Text(value).font(.cairo(14, .extraBold)).foregroundStyle(Color.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
    }
}

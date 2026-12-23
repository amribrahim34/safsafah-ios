import SafsafahCore
import SwiftUI

let routineSand = Color(red: 0xFA / 255, green: 0xF7 / 255, blue: 0xF2 / 255)

struct Pill: View {
    let text: String
    let background: Color
    let color: Color
    var border: Color?

    var body: some View {
        Text(text).font(.cairo(12, .semiBold)).foregroundStyle(color)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(background, in: Capsule())
            .overlay { if let border { Capsule().stroke(border, lineWidth: 1) } }
    }
}

struct RoutineCard: View {
    let routine: RoutineSummary
    let onOpen: () -> Void

    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
        let intro = routine.intro(isArabic)
        let results = routine.results(isArabic)
        let concerns = Array(routine.skinConcerns.prefix(3))
        return Button(action: onOpen) {
            VStack(spacing: 0) {
                if !routine.previewImages.isEmpty {
                    HStack(spacing: 1) {
                        ForEach(routine.previewImages, id: \.self) { url in
                            AsyncImage(url: URL(string: url)) { $0.resizable().scaledToFit() } placeholder: { Color.clear }
                                .padding(8)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .background(Color.white)
                        }
                    }
                    .frame(height: 116)
                    .background(Color.dividerLine)
                }
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Pill(text: routine.isHair ? L("شعر", "Hair") : L("بشرة", "Skin"),
                             background: .primaryLight, color: .primaryDark)
                        Spacer()
                        Text(L("\(routine.stepsCount) خطوات", "\(routine.stepsCount) steps"))
                            .font(.cairo(14, .bold)).foregroundStyle(Color.brandPrimary)
                    }
                    Text(routine.name(isArabic)).font(.cairo(16, .extraBold)).foregroundStyle(Color.ink)
                        .padding(.top, 10)
                    if !intro.isEmpty {
                        Text(intro).font(.cairo(14)).foregroundStyle(Color.textSecondary).lineLimit(2).padding(.top, 4)
                    }
                    if !concerns.isEmpty {
                        FlowLayout {
                            ForEach(concerns) { Pill(text: $0.name(isArabic), background: routineSand, color: .textPrimary) }
                        }
                        .padding(.top, 10)
                    }
                    if !results.isEmpty {
                        Text(L("النتائج: ", "Results: ") + results)
                            .font(.cairo(12, .medium)).foregroundStyle(Color.textSecondary).padding(.top, 10)
                    }
                    HStack(spacing: 4) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(L("إجمالي الروتين", "Whole routine"))
                                .font(.cairo(11)).foregroundStyle(Color.textSecondary)
                            Text(formatPrice(routine.totalPrice))
                                .font(.cairo(16, .extraBold)).foregroundStyle(Color.brandPrimary)
                        }
                        Spacer()
                        Text(L("عرض الروتين", "View routine")).font(.cairo(14, .bold))
                        Image(systemName: "arrow.forward").font(.system(size: 15))
                    }
                    .foregroundStyle(Color.brandPrimary)
                    .padding(.top, 14)
                }
                .padding(16)
            }
            .multilineTextAlignment(.leading)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.dividerLine, lineWidth: 1))
            .shadow(color: .black.opacity(0.06), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
        .disabled(routine.slug(isArabic).isEmpty)
    }
}

struct PillChip: View {
    let label: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label).font(.cairo(14, .bold)).foregroundStyle(selected ? Color.white : .primaryDark)
                .padding(.horizontal, 18).frame(minHeight: 40)
                .background(selected ? Color.brandPrimary : .white, in: Capsule())
                .overlay(Capsule().stroke(selected ? Color.brandPrimary : .dividerLine, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

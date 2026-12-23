import SafsafahCore
import SwiftUI

/// One numbered step: the product and how to use it.
struct RoutineStepCard: View {
    let step: RoutineStep
    let number: Int
    let isLast: Bool
    let showsSchedule: Bool

    private var isArabic: Bool { AppLanguage.current() == .ar }

    private var chips: [String] {
        var chips: [String] = []
        if showsSchedule { chips += [step.period.label, step.frequencyLabel] }
        let amount = step.amount(isArabic)
        if !amount.isEmpty { chips.append(L("الكمية: \(amount)", "Amount: \(amount)")) }
        if let wait = step.waitMinutes { chips.append(L("انتظر \(wait) دقيقة", "Wait \(wait) min")) }
        return chips
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            timeline
            VStack(alignment: .leading, spacing: 6) {
                title
                details
            }
            .padding(.bottom, isLast ? 8 : 18)
        }
        .padding(.horizontal, 16)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var timeline: some View {
        VStack(spacing: 4) {
            Text(verbatim: "\(number)").font(.cairo(14, .extraBold)).foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(Color.brandPrimary, in: Circle())
            if !isLast { Color.sage.opacity(0.5).frame(width: 2).frame(maxHeight: .infinity) }
        }
    }

    private var title: some View {
        let label = step.label(isArabic)
        return HStack(spacing: 8) {
            Text(label.isEmpty ? L("الخطوة \(number)", "Step \(number)") : label)
                .font(.cairo(14, .extraBold)).foregroundStyle(Color.ink)
            if step.isOptional {
                Pill(text: L("اختياري", "Optional"), background: .white, color: .sage, border: .sage)
            }
        }
        .frame(minHeight: 32)
    }

    private var details: some View {
        let instructions = step.instructions(isArabic)
        let warning = step.warning(isArabic)
        return VStack(alignment: .leading, spacing: 10) {
            RoutineProductRow(product: step.product)
            if !chips.isEmpty {
                FlowLayout {
                    ForEach(chips, id: \.self) { Pill(text: $0) }
                }
            }
            if !instructions.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    Text(L("طريقة الاستخدام", "How to use"))
                        .font(.cairo(11, .bold)).foregroundStyle(Color.textSecondary)
                    Text(instructions).font(.cairo(14)).foregroundStyle(Color.textPrimary.opacity(0.9))
                }
            }
            if !warning.isEmpty { caution(warning) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.dividerLine, lineWidth: 1))
    }

    private func caution(_ warning: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 14))
            Text(L("انتبهي: ", "Careful: ") + warning).font(.cairo(12))
        }
        .foregroundStyle(Color.warningText)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color.warningFill, in: RoundedRectangle(cornerRadius: 12))
    }
}

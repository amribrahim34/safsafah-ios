import SafsafahCore
import SwiftUI

/// The loaded routine: hero, schedule, advice, questions and "add all".
struct RoutineContent: View {
    let routine: RoutineDetail
    @State private var chosen: StepGroup?

    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
        let schedule = routine.schedule
        let groups = StepGroup.allCases.filter { !$0.steps(schedule).isEmpty }
        let current = chosen.flatMap { groups.contains($0) ? $0 : nil } ?? groups.first
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    RoutineHero(routine: routine)
                    if let current {
                        steps(groups, current, current.steps(schedule))
                    } else {
                        Text(L("لم تتم إضافة خطوات لهذا الروتين بعد.", "This routine has no steps yet."))
                            .font(.cairo(16)).foregroundStyle(Color.textSecondary).multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity).padding(32)
                    }
                    advice
                    questions
                }
                .padding(.bottom, 16)
            }
            if !routine.steps.isEmpty { RoutineAddBar(routine: routine) }
        }
    }

    @ViewBuilder private func steps(_ groups: [StepGroup], _ current: StepGroup, _ steps: [RoutineStep]) -> some View {
        heading(L("جدول الروتين", "Your schedule"), top: 24, bottom: 10)
        if groups.count > 1 {
            HStack(spacing: 8) {
                ForEach(groups, id: \.self) { group in
                    SelectableChip(label: group.label, isSelected: group == current) { chosen = group }
                }
            }
            .padding(.horizontal, 16).padding(.bottom, 14)
        }
        ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
            RoutineStepCard(step: step, number: index + 1, isLast: index == steps.count - 1,
                            showsSchedule: current == .extras)
        }
    }

    @ViewBuilder private var advice: some View {
        let dos = routine.dos(isArabic)
        let donts = routine.donts(isArabic)
        if !dos.isEmpty { AdviceCard(title: L("افعلي", "Do"), lines: dos, isGood: true) }
        if !donts.isEmpty { AdviceCard(title: L("تجنبي", "Don't"), lines: donts, isGood: false) }
    }

    @ViewBuilder private var questions: some View {
        let faqs = routine.faqs(isArabic)
        if !faqs.isEmpty {
            heading(L("أسئلة شائعة", "Common questions"), top: 20, bottom: 6)
            ForEach(Array(faqs.enumerated()), id: \.offset) { _, faq in
                FaqRow(question: faq.question, answer: faq.answer).padding(.horizontal, 16)
            }
        }
    }

    private func heading(_ text: String, top: CGFloat, bottom: CGFloat) -> some View {
        Text(text).font(.cairo(20, .extraBold)).foregroundStyle(Color.ink)
            .padding(.horizontal, 16).padding(.top, top).padding(.bottom, bottom)
    }
}

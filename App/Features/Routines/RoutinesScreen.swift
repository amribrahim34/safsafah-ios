import SafsafahCore
import SwiftUI

struct RoutinesScreen: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router

    private var model: RoutineModel { app.routineModel }

    var body: some View {
        ChromeScrollView {
            LazyVStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(L("روتينات العناية", "Care routines")).font(.cairo(24, .extraBold)).foregroundStyle(Color.ink)
                    Text(L("خطوات واضحة صباحًا ومساءً، ومنتجات مختارة لكل خطوة. أضيفي الروتين كله للسلة بضغطة واحدة.",
                           "Clear morning and evening steps with a product picked for each one. Add the whole routine to your cart in one tap."))
                        .font(.cairo(16)).foregroundStyle(Color.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16).padding(.vertical, 20)
                .background(Color.sand)

                HStack(spacing: 8) {
                    filter(nil, L("الكل", "All"))
                    filter(RoutineSummary.targetSkin, L("البشرة", "Skin"))
                    filter(RoutineSummary.targetHair, L("الشعر", "Hair"))
                    Spacer()
                }
                .padding(.horizontal, 16).padding(.vertical, 12)

                if model.isLoading {
                    ProgressView().tint(.brandPrimary).padding(48)
                } else if model.failed {
                    MessageWithAction(message: L("تعذر تحميل الروتينات.", "We couldn't load the routines."),
                                      action: L("حاول مرة أخرى", "Try again")) {
                        model.loadList(target: model.target, force: true)
                    }
                } else if model.routines.isEmpty {
                    Text(L("لا توجد روتينات هنا حاليًا.", "There are no routines here yet."))
                        .font(.cairo(16)).foregroundStyle(Color.textSecondary).multilineTextAlignment(.center)
                        .padding(32)
                } else {
                    ForEach(model.routines) { routine in
                        RoutineCard(routine: routine) { router.openRoutine(routine) }
                            .padding(.horizontal, 16).padding(.vertical, 6)
                    }
                }
            }
            .padding(.bottom, 24)
        }
        .background(Color.white)
        .task { model.loadList(target: model.target) }
    }

    private func filter(_ target: String?, _ label: String) -> some View {
        SelectableChip(label: label, isSelected: model.target == target) { model.loadList(target: target) }
    }
}

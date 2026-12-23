import SafsafahCore
import SwiftUI

struct RoutineDetailScreen: View {
    let slug: String
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router

    private var model: RoutineModel { app.routineModel }

    var body: some View {
        VStack(spacing: 0) {
            header
            switch model.detail {
            case .loading:
                ProgressView().tint(.brandPrimary).frame(maxWidth: .infinity, maxHeight: .infinity)
            case .failed:
                MessageWithAction(message: L("تعذر تحميل الروتين.", "We couldn't load this routine."),
                                  action: L("حاول مرة أخرى", "Try again")) { model.openDetail(slug) }
                    .frame(maxHeight: .infinity)
            case .notFound:
                MessageWithAction(message: L("هذا الروتين غير متاح حاليًا.", "This routine isn't available right now."),
                                  action: L("كل الروتينات", "All routines")) { router.routineSlug = nil }
                    .frame(maxHeight: .infinity)
            case .ready(let routine):
                RoutineContent(routine: routine)
            }
        }
        .background(Color.white)
        .task(id: slug) { model.openDetail(slug) }
    }

    private var header: some View {
        HStack(spacing: 0) {
            IconButton(systemName: "arrow.backward", label: L("رجوع", "Back")) { router.routineSlug = nil }
            Text(L("الروتينات", "Routines")).font(.cairo(14, .bold)).foregroundStyle(Color.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            if case .ready(let routine) = model.detail {
                IconButton(systemName: "square.and.arrow.up", label: L("مشاركة", "Share")) {
                    router.shareTarget = ShareTarget(title: routine.summary.name(AppLanguage.current() == .ar),
                                                     url: Site.routineURL(slug))
                }
            }
        }
        .padding(.horizontal, 4).padding(.vertical, 2)
    }
}

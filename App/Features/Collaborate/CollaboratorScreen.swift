import SafsafahCore
import SwiftUI

struct CollaboratorScreen: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router

    private var store: CollaboratorStore { app.collaborator }
    private var draft: CollaboratorState { app.collaborator.state }
    private var isLoggedIn: Bool { app.user != nil }
    private var collaboration: Collaboration? { isLoggedIn ? draft.collaboration : nil }
    private var canApply: Bool { collaboration?.canApply == true }
    private var member: Collaboration? { canApply ? nil : collaboration }

    var body: some View {
        ScrollViewReader { scroll in
            ChromeScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    CollaboratorHero(onApply: applyAction(scroll))
                    if let member {
                        MembershipView(collaboration: member, justApplied: draft.justApplied)
                    } else {
                        CollaboratorSteps()
                        CollaboratorBenefits()
                    }
                    application
                        .padding(16)
                        .id("form")
                    CollaboratorPromise()
                    CollaboratorQuestions()
                }
            }
        }
        .background(Color.white)
        .task(id: isLoggedIn) {
            if isLoggedIn { await store.load() } else { store.reset() }
        }
    }

    /// Guests sign in first; members have nothing to apply for.
    private func applyAction(_ scroll: ScrollViewProxy) -> (() -> Void)? {
        if !isLoggedIn { return { router.authReason = .collaborate } }
        guard canApply else { return nil }
        return { withAnimation { scroll.scrollTo("form", anchor: .top) } }
    }

    @ViewBuilder private var application: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !isLoggedIn {
                Text(L("ملفك كمتعاون مرتبط بحسابك على صفصافة. سجّل الدخول للتقديم.",
                       "Your collaborator profile is attached to your Safsafah account. Sign in to apply."))
                    .font(.cairo(16)).foregroundStyle(Color.textSecondary)
                PrimaryButton(title: L("سجّل الدخول وقدّم طلبك", "Sign in to apply"), color: .ink, cornerRadius: 26) {
                    router.authReason = .collaborate
                }
            } else if draft.isLoading && draft.collaboration == nil {
                ProgressView().frame(maxWidth: .infinity)
            } else if let error = draft.loadError {
                Text(error).font(.cairo(14)).foregroundStyle(Color.errorRed)
                PrimaryButton(title: L("إعادة المحاولة", "Try again"), color: .ink, cornerRadius: 26) {
                    Task { await store.load() }
                }
            } else if canApply {
                ApplicationFormView()
            }
        }
    }
}

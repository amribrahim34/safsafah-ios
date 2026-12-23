import SafsafahCore
import SwiftUI
import UIKit

struct ApplicationFormView: View {
    @Environment(AppModel.self) private var app

    private var store: CollaboratorStore { app.collaborator }
    private var draft: CollaboratorState { app.collaborator.state }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CollaboratorTitle(text: L("قدّم طلب الانضمام", "Apply to join"))
            if draft.collaboration?.profile?.status == "REJECTED" {
                Text(L("لم نتمكن من قبول طلبك السابق. يمكنك التقديم مرة أخرى بروابط محدّثة.",
                       "We could not approve your last application. You are welcome to apply again with updated links."))
                    .font(.cairo(14)).foregroundStyle(Color.discountRed)
            }
            Text(L("أضف رابطاً واحداً على الأقل لحسابك أو صفحتك.", "Add at least one link to your profile or page."))
                .font(.cairo(14)).foregroundStyle(Color.textSecondary)
            field(.instagram, L("رابط إنستجرام", "Instagram link"), .URL)
            field(.tiktok, L("رابط تيك توك", "TikTok link"), .URL)
            field(.facebook, L("رابط فيسبوك", "Facebook link"), .URL)
            field(.youtube, L("رابط يوتيوب", "YouTube link"), .URL)
            field(.code, L("الكود الذي تفضّله (اختياري)", "Code you would like (optional)"))
            field(.method, L("طريقة استلام الأرباح (اختياري)", "Payout method (optional)"))
            field(.details, L("الرقم أو الحساب (اختياري)", "Number or account (optional)"))
            if let error = draft.formError {
                Text(error).font(.cairo(14)).foregroundStyle(Color.errorRed)
            }
            PrimaryButton(title: draft.isSubmitting ? L("جارٍ الإرسال…", "Sending…") : L("أرسل الطلب", "Send application"),
                          color: .ink, cornerRadius: 26, isEnabled: !draft.isSubmitting) { store.submit() }
        }
    }

    private func field(_ field: ApplicationField, _ label: String, _ keyboard: UIKeyboardType = .default) -> some View {
        let error = draft.errors[field]
        return VStack(alignment: .leading, spacing: 4) {
            TextField(label, text: Binding(get: { draft.values[field] ?? "" }, set: { store.set(field, $0) }))
                .keyboardType(keyboard)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .outlined(isError: error != nil)
            if let error {
                Text(error).font(.cairo(12)).foregroundStyle(Color.errorRed).padding(.horizontal, 16)
            }
        }
    }
}

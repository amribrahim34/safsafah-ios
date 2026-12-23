import SafsafahCore
import SwiftUI

struct CollaboratorTitle: View {
    let text: String

    var body: some View {
        Text(text).font(.cairo(20, .extraBold)).foregroundStyle(Color.ink)
    }
}

/// A marker, a bold line and its explanation.
private struct NumberedPoint: View {
    let title: String
    let description: String
    let marker: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(marker).font(.cairo(24, .extraBold)).foregroundStyle(Color.brandPrimary)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.cairo(16, .bold)).foregroundStyle(Color.textPrimary)
                Text(description).font(.cairo(14)).foregroundStyle(Color.textSecondary)
            }
        }
    }
}

struct CollaboratorSteps: View {
    var body: some View {
        let items = [
            (L("قدّم طلبك", "Apply"),
             L("سجّل الدخول واملأ طلباً قصيراً: أين يتابعك جمهورك وما الكود الذي تفضّله.",
               "Log in and fill in a short application: where your audience follows you and the code you would like.")),
            (L("احصل على كودك", "Get your code"),
             L("بعد الموافقة ننشئ لك كود الخصم الخاص بك ونتفق معك على نسبة العمولة.",
               "Once we approve you, we create your personal promo code and agree your commission rate with you.")),
            (L("شاركه", "Share it"),
             L("كل من يكتبه عند إتمام الطلب يحصل على الخصم، ويُسجَّل الطلب باسمك.",
               "Anyone who enters it at checkout gets the discount, and the order is linked to you.")),
            (L("اربح واستلم أرباحك", "Earn and get paid"),
             L("عند تسليم الطلب تُضاف عمولتك إلى رصيدك. الطلبات الملغاة والمستردة لا تحقق شيئاً.",
               "When an order is delivered, your commission is added to your balance. Canceled and refunded orders earn nothing.")),
        ]
        return VStack(alignment: .leading, spacing: 14) {
            CollaboratorTitle(text: L("طريقة العمل", "How it works"))
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in NumberedPoint(title: item.0, description: item.1, marker: "\(index + 1)") }
        }
        .padding(16)
    }
}

struct CollaboratorBenefits: View {
    var body: some View {
        let items = [
            (L("كود يحمل اسمك", "A code with your name on it"),
             L("يحصل متابعوك على خصم حقيقي، فيسهل عليهم أن يستجيبوا لترشيحك.",
               "Your followers get a real discount, so recommending Safsafah is easy to say yes to.")),
            (L("عمولة على كل طلب مكتمل", "Commission on every completed order"),
             L("تربح نسبة من قيمة الطلب بعد الخصم، دون احتساب الشحن.",
               "You earn a percentage of the order value after the discount, with shipping excluded.")),
            (L("متابعة كل شيء", "See everything"),
             L("ترى كودك وأرباحك والطلبات التي تمت به.", "Your code, your earnings and the orders made with it.")),
        ]
        return VStack(alignment: .leading, spacing: 14) {
            CollaboratorTitle(text: L("ماذا تحصل عليه", "What you get"))
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in NumberedPoint(title: item.0, description: item.1, marker: "•") }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.primaryLight)
    }
}

struct CollaboratorPromise: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L("ما نطلبه منك", "What we ask in return")).font(.cairo(16, .bold)).foregroundStyle(Color.ink)
            Text(L("رشّح المنتجات بصدق وقل لجمهورك ما تراه حقاً. نرجو ألا تَعِد بنتائج طبية، وألا تقدّم منتجاً تجميلياً على أنه علاج.",
                   "Recommend products honestly and tell your audience what you really think. Please do not promise medical results or present a cosmetic product as a treatment."))
                .font(.cairo(14)).foregroundStyle(Color.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.primaryLight, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.brandPrimary.opacity(0.25), lineWidth: 1))
        .padding(16)
    }
}

struct CollaboratorQuestions: View {
    var body: some View {
        let items = [
            (L("هل الانضمام مجاني؟", "Does it cost anything to join?"),
             L("نعم. الانضمام مجاني، ولا يوجد حد أدنى من الطلبات.",
               "No. Joining is free, and there is no minimum number of orders.")),
            (L("متى يُحتسب الطلب؟", "When does an order count?"),
             L("بعد تسليمه. الطلبات الملغاة أو المستردة أو الفاشلة لا تحقق عمولة.",
               "Once it has been delivered. Canceled, refunded or failed orders earn no commission.")),
            (L("كيف أستلم أرباحي؟", "How do I get paid?"),
             L("نحوّل أرباحك إلى الحساب الذي زوّدتنا به، مثل محفظة إلكترونية أو حساب بنكي.",
               "We transfer your earnings to the account you gave us, such as a mobile wallet or a bank account.")),
        ]
        return VStack(alignment: .leading, spacing: 0) {
            CollaboratorTitle(text: L("أسئلة قد تخطر لك", "Questions you may have")).padding(.bottom, 12)
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in FaqRow(question: item.0, answer: item.1) }
        }
        .padding(16)
    }
}

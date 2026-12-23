import SafsafahCore
import SwiftUI

struct DeliveryFormSection: View {
    @Binding var form: DeliveryForm

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CheckoutTitle(text: L("تفاصيل التوصيل", "Delivery Details"))
            LabeledField(label: L("الاسم بالكامل", "Full name"),
                         text: binding(\.name) { $0.setName($1) }, isError: form.nameError)
                .textContentType(.name)
            LabeledField(label: L("عنوان التوصيل", "Delivery Address"),
                         text: binding(\.address) { $0.setAddress($1) }, isError: form.addressError, axis: .vertical)
                .textContentType(.fullStreetAddress)
            LabeledField(label: L("رقم الهاتف", "Phone Number"),
                         text: binding(\.phone) { $0.setPhone($1) }, isError: form.phoneError)
                .keyboardType(.phonePad)
                .textContentType(.telephoneNumber)
            LabeledField(label: L("ملاحظات للتوصيل (اختياري)", "Delivery notes (optional)"),
                         text: $form.notes, axis: .vertical)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func binding(
        _ path: KeyPath<DeliveryForm, String>, set: @escaping (inout DeliveryForm, String) -> Void
    ) -> Binding<String> {
        Binding(get: { form[keyPath: path] }, set: { set(&form, $0) })
    }
}

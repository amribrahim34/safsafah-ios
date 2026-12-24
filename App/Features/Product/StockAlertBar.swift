import SafsafahCore
import SwiftUI

/// The bottom bar of a sold-out product: one tap when signed in, a short sheet for guests.
struct StockAlertBar: View {
    @State private var flow: StockAlertFlow
    @State private var state = StockAlertState.idle
    @State private var sheetOpen = false
    @State private var email = ""
    @State private var mobile = ""

    @MainActor
    init(flow: StockAlertFlow) {
        _flow = State(initialValue: flow)
    }

    var body: some View {
        VStack(spacing: 6) {
            Button {
                if flow.needsEmail { sheetOpen = true } else { send() }
            } label: {
                label
            }
            .disabled(state == .sending || state == .done)
            .accessibilityIdentifier("notifyMe")
            if case .failed(let message) = state, !sheetOpen {
                Text(message).font(.cairo(12)).foregroundStyle(Color.errorRed)
            }
        }
        .onAppear { flow.onChange = { new in
            state = new
            if new == .done { sheetOpen = false }
        } }
        .sheet(isPresented: $sheetOpen) { form }
    }

    private var label: some View {
        HStack(spacing: 8) {
            Image(systemName: state == .done ? "checkmark.circle.fill" : "bell.fill")
            Text(state == .done ? L("هنبلغك أول ما يتوفر", "We'll let you know")
                                : L("أبلغني عند التوفر", "Notify me when available"))
                .font(.cairo(15, .bold))
                .lineLimit(1)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: 8))
    }

    private var form: some View {
        VStack(spacing: 16) {
            LabeledField(label: L("البريد الإلكتروني", "Email"), text: $email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            LabeledField(label: L("رقم الموبايل (اختياري)", "Mobile number (optional)"), text: $mobile)
                .keyboardType(.phonePad)
            if case .failed(let message) = state {
                Text(message).font(.cairo(12)).foregroundStyle(Color.errorRed)
            }
            Button(action: send) { label }
                .disabled(state == .sending || email.isEmpty)
        }
        .padding(16)
        .presentationDetents([.medium])
    }

    private func send() {
        Task { @MainActor in await flow.submit(email: email, mobile: mobile) }
    }
}

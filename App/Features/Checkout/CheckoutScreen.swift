import SafsafahCore
import SwiftUI

struct CheckoutScreen: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router
    @Environment(CartModel.self) private var cart
    @State private var form = DeliveryForm()

    private var store: CheckoutStore { app.checkout }
    private var state: CheckoutState { app.checkout.state }

    private var totals: CheckoutTotals {
        CheckoutTotals(cartSubtotal: cart.subtotal, promo: state.promo,
                       points: app.user != nil ? state.points : nil, usePoints: state.usePoints)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if let order = state.placedOrder {
                OrderSuccessView(order: order, onDone: leave)
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        OrderSummaryCard(totals: totals, promoCode: state.promo?.code)
                        PromoCodeCard()
                        PointsCard(redeemable: totals.redeemablePoints)
                        CashOnDeliveryCard()
                        DeliveryFormSection(form: $form)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                }
                .scrollDismissesKeyboard(.interactively)
                submitBar
            }
        }
        .background(Color.screenBackground)
        .task {
            form = DeliveryForm(name: app.user?.name ?? "", phone: app.user?.mobile ?? "")
            await store.begin()
        }
    }

    private var header: some View {
        HStack(spacing: 0) {
            IconButton(systemName: "arrow.backward", label: L("رجوع", "Back"), color: .textPrimary, action: leave)
            Text(L("تأكيد الطلب", "Place Order")).font(.cairo(20, .bold)).foregroundStyle(Color.textPrimary)
                .padding(.horizontal, 8)
            Spacer()
        }
        .padding(.horizontal, 4)
        .frame(height: 64)
    }

    private var submitBar: some View {
        VStack(spacing: 8) {
            if let error = state.error {
                Text(error).font(.cairo(12)).foregroundStyle(Color.errorRed).multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            PrimaryButton(title: L("تأكيد الطلب", "Place Order"), fontSize: 16,
                          isLoading: state.isPlacingOrder, isEnabled: !state.isApplyingPromo) {
                guard form.validate() else { return }
                store.placeOrder(name: form.name, address: form.address, phone: form.phone, notes: form.notes)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.screenBackground.shadow(.drop(color: .black.opacity(0.12), radius: 8, y: -2)))
    }

    private func leave() {
        store.reset()
        router.navigate(.home)
    }
}

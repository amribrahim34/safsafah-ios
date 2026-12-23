import XCTest
@testable import SafsafahCore

final class CartLogicTests: XCTestCase {
    func testDeliveryFee() {
        XCTAssertEqual(deliveryFee(for: 0), 0)
        XCTAssertEqual(deliveryFee(for: 2000), 50)
        XCTAssertEqual(deliveryFee(for: 2000.5), 0)
    }

    func testEgyptMobile() {
        for good in ["01012345678", "+201112345678", "201212345678", " 1512345678 "] {
            XCTAssertTrue(isEgyptMobile(good), good)
        }
        for bad in ["0101234567", "01312345678", "٠١٠١٢٣٤٥٦٧٨", ""] { XCTAssertFalse(isEgyptMobile(bad), bad) }
    }

    func testTotals() {
        let points = PointsInfo(balance: 1500, balanceValue: 150, pointValue: 0.1, pointsPerEgp: 1, minPointsToRedeem: 100)
        let promo = PromoQuote(code: "X", subtotal: 1200, discount: 200)
        let totals = CheckoutTotals(cartSubtotal: 1000, promo: promo, points: points, usePoints: true)
        XCTAssertEqual(totals.redeemablePoints, 1500)
        XCTAssertEqual(totals.total, 1200 - 200 - 150 + 50)
        XCTAssertEqual(CheckoutTotals(cartSubtotal: 2500, promo: nil, points: points, usePoints: false).total, 2500)
    }
}

final class RoutineMessageTests: XCTestCase {
    func testAddedMessage() {
        let message = routineAddedMessage(added: 2, alreadyThere: 1, soldOut: 0)
        XCTAssertTrue(message.contains("2") && message.contains("1"), message)
        // Nothing new: the counts are left out.
        XCTAssertFalse(routineAddedMessage(added: 0, alreadyThere: 3, soldOut: 1).contains("3"))
    }
}

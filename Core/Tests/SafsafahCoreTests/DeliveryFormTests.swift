import XCTest
@testable import SafsafahCore

final class DeliveryFormTests: XCTestCase {
    func testEveryWrongFieldIsMarked() {
        var form = DeliveryForm()
        XCTAssertFalse(form.validate())
        XCTAssertTrue(form.nameError && form.addressError && form.phoneError)
    }

    func testACompleteFormPasses() {
        var form = DeliveryForm(name: "Mona", phone: "01012345678")
        form.setAddress("Cairo")
        XCTAssertTrue(form.validate())
    }
}

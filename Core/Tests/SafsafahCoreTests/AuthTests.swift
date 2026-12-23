import Foundation
import XCTest
@testable import SafsafahCore

final class AuthTests: XCTestCase {
    private var session: SessionManager!
    private var auth: AuthRepository!

    override func setUp() {
        session = SessionManager(defaults: UserDefaults(suiteName: "tests.\(UUID().uuidString)")!)
        auth = AuthRepository(api: session.client(session: Stub.session()), session: session)
        Stub.status = 200
        Stub.log = []
        Stub.routes = [:]
        Stub.body = #"{"token":"t","user":{"id":1,"name":"Mona","mobile":null},"is_new_user":true}"#
    }

    func testLoginStartsTheSession() async throws {
        try await auth.login(identifier: " m@gmail.com ", password: "p")
        XCTAssertEqual(Stub.log, ["POST auth/login"])
        XCTAssertEqual(session.state.user?.name, "Mona")
        auth.logout()
        XCTAssertFalse(session.isLoggedIn)
    }

    func testRejectedLoginKeepsTheShopperOut() async {
        Stub.status = 422
        Stub.body = #"{"message":"bad"}"#
        do {
            try await auth.login(identifier: "0100", password: "p")
            XCTFail("should throw")
        } catch {
            XCTAssertEqual(error as? APIError, .server(status: 422, message: "bad"))
        }
        XCTAssertFalse(session.isLoggedIn)
    }

    func testForms() {
        XCTAssertNotNil(loginProblem(identifier: " ", password: "p"))
        XCTAssertNil(loginProblem(identifier: "0100", password: "p"))
        XCTAssertNotNil(registerProblem(name: "n", email: "e", phone: "1", password: "123456"))
        XCTAssertNotNil(registerProblem(name: "n", email: "e@x", phone: "1", password: "12345"))
        XCTAssertNil(registerProblem(name: "n", email: "e@x", phone: "1", password: "123456"))
    }
}

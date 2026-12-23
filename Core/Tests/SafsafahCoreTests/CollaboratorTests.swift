import XCTest
@testable import SafsafahCore

final class CollaboratorTests: XCTestCase {
    private var repository: CollaboratorRepository!

    override func setUp() {
        repository = CollaboratorRepository(api: APIClient(session: Stub.session()))
        Stub.status = 200
        Stub.log = []
        Stub.routes = [:]
    }

    func testNeverAppliedCanApply() async throws {
        Stub.body = #"{"data":null}"#
        let result = try await repository.profile()
        XCTAssertTrue(result.canApply)
    }

    func testActiveMember() async throws {
        Stub.body = #"{"data":{"id":1,"status":"ACTIVE","commissionRate":"7.5","promoCodes":[{"code":"MONA","discount":10,"isPercent":true,"active":true}]},"stats":{"monthEarned":"120"}}"#
        let result = try await repository.profile()
        XCTAssertFalse(result.canApply)
        XCTAssertEqual(result.profile?.commissionRate, 7.5)
        XCTAssertEqual(result.profile?.promoCodes.first?.code, "MONA")
        XCTAssertEqual(result.stats?.monthEarned, 120)
    }

    func testTakenCodeAndConflict() async {
        for (status, body, expected) in [
            (422, #"{"errors":{"requested_code":["taken"]}}"#, CollaboratorError.codeTaken),
            (422, #"{"errors":{"instagram_url":["bad"]}}"#, .failed),
            (409, "{}", .alreadyApplied),
        ] {
            Stub.status = status
            Stub.body = body
            do {
                _ = try await repository.apply([.instagram: "https://instagram.com/x"])
                XCTFail("should throw")
            } catch {
                XCTAssertEqual(error as? CollaboratorError, expected)
            }
        }
    }
}

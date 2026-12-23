import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import XCTest
@testable import SafsafahCore

final class Stub: URLProtocol {
    static var status = 200
    static var body = ""
    static var last: URLRequest?
    /// "METHOD path" of every request, and answers that override `body`.
    static var log: [String] = []
    static var routes: [String: String] = [:]

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}
    override func startLoading() {
        Self.last = request
        let line = "\(request.httpMethod ?? "") \(request.url!.path.replacingOccurrences(of: "/api/app/", with: ""))"
        Self.log.append(line)
        let response = HTTPURLResponse(url: request.url!, statusCode: Self.status, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data((Self.routes[line] ?? Self.body).utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    static func session() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Stub.self]
        return URLSession(configuration: config)
    }
}

final class CoreTests: XCTestCase {
    override func tearDown() { AppLanguage.current = { .ar } }

    func testLanguage() {
        XCTAssertEqual(L("أ", "a"), "أ")
        AppLanguage.current = { .en }
        XCTAssertEqual(L("أ", "a"), "a")
    }

    func testNum() throws {
        let values = try JSONDecoder().decode([Num].self, from: Data(#"[99.5,"99.50"]"#.utf8))
        XCTAssertEqual(values, [Num(99.5), Num(99.5)])
    }

    func testPage() throws {
        let page = try JSONDecoder().decode(Page<Int>.self, from: Data(#"{"data":[1],"meta":{"current_page":1,"last_page":2}}"#.utf8))
        XCTAssertEqual(page.data, [1])
        XCTAssertTrue(page.hasNextPage)
    }

    func testRequest() {
        AppLanguage.current = { .en }
        let client = APIClient(token: { "t" })
        let request = client.request("products", query: [URLQueryItem(name: "limit", value: "2")])
        XCTAssertEqual(request.url?.absoluteString, "https://api.safsafah.com/api/app/products?limit=2")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer t")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Accept-Language"), "en")
        XCTAssertEqual(client.request("../orders").url?.absoluteString, "https://api.safsafah.com/api/orders")
    }

    private func error(_ status: Int, _ body: String, onUnauthorized: @escaping () -> Void = {}) async -> APIError? {
        Stub.status = status
        Stub.body = body
        let client = APIClient(session: Stub.session(), token: { "t" }, onUnauthorized: onUnauthorized)
        do {
            let _: DataEnvelope<Int> = try await client.get("x")
            return nil
        } catch {
            return error as? APIError
        }
    }

    func testErrors() async {
        let validation = await error(422, #"{"message":"m","errors":{"phone":["bad phone"]}}"#)
        XCTAssertEqual(validation, .server(status: 422, message: "bad phone"))
        let server = await error(500, #"{"message":"SQL secret"}"#)
        XCTAssertEqual(server, .server(status: 500, message: nil))
        var loggedOut = false
        _ = await error(401, "{}", onUnauthorized: { loggedOut = true })
        XCTAssertTrue(loggedOut)
    }
}

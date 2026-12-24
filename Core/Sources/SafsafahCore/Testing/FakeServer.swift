#if DEBUG
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// The API as the UI tests see it: fixed answers, and nothing ever leaves the phone, so no
/// test can create a real order. Compiled into debug builds only.
public final class FakeServer: URLProtocol {
    public static func session() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [FakeServer.self]
        return URLSession(configuration: config)
    }

    override public class func canInit(with request: URLRequest) -> Bool { true }
    override public class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override public func stopLoading() {}

    override public func startLoading() {
        let path = request.url?.path.replacingOccurrences(of: "/api/app/", with: "") ?? ""
        let answer = Self.answer(request.httpMethod ?? "GET", path)
        let response = HTTPURLResponse(url: request.url!, statusCode: answer == nil ? 404 : 200,
                                       httpVersion: nil, headerFields: ["Content-Type": "application/json"])!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data((answer ?? #"{"message":"Not faked"}"#).utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    // MARK: - Answers

    private static func answer(_ method: String, _ path: String) -> String? {
        switch (method, path) {
        case ("GET", "products"):
            return #"{"data":[\#(cleanser),\#(serum)],"meta":{"current_page":1,"last_page":1,"total":2}}"#
        case ("GET", "products/1"): return data(cleanser)
        case ("GET", "products/2"): return data(serum)
        case ("GET", "home/new-arrival-products"): return data("[\(cleanser),\(serum)]")
        case ("GET", "home/sections"), ("GET", "home/best-seller-products"), ("GET", "home/categories"),
             ("GET", "home/brands"), ("GET", "wishlist"), ("GET", "filters/hair-types"),
             ("GET", "filters/hair-concerns"):
            return data("[]")
        // No contact links, so no chat button covers the screen.
        case ("GET", "settings"): return data("{}")
        case ("GET", "filters/categories"): return data(#"[{"id":1,"nameAr":"عناية","nameEn":"Care"}]"#)
        case ("GET", "filters/brands"): return data(#"[{"id":1,"nameAr":"ماركة","nameEn":"Test Brand"}]"#)
        case ("GET", "filters/skin-types"): return data(#"[{"id":1,"name_ar":"بشرة جافة","name_en":"Dry Skin"}]"#)
        case ("GET", "filters/skin-concerns"): return data(#"[{"id":1,"name_ar":"حب الشباب","name_en":"Acne"}]"#)
        case ("GET", "filters/active-ingredients"):
            return data(#"[{"id":1,"nameAr":"نياسيناميد","nameEn":"Niacinamide"}]"#)
        case ("GET", "routines"): return data("[\(routine)]")
        case ("GET", "routines/test-routine"): return data(routine)
        case ("POST", "orders/guest"): return #"{"order":\#(order)}"#
        case ("POST", "orders"): return data(order)
        case ("POST", "auth/login"), ("POST", "auth/register"):
            return #"{"token":"fake-token","user":{"id":1,"name":"Test Shopper","email":"test@example.com"}}"#
        case ("GET", "cart"), ("POST", "cart/items"): return data(#"{"items":[]}"#)
        case ("POST", "products/1/stock-alert"), ("POST", "products/2/stock-alert"): return data(#"{"subscribed":true}"#)
        case ("GET", "points"): return data(#"{"balance":0}"#)
        case ("POST", "beauty-profile"): return data(#"{"id":1}"#)
        default: return nil
        }
    }

    private static func data(_ json: String) -> String { #"{"data":\#(json)}"# }

    private static let cleanser = product(1, "غسول تجريبي", "Test Cleanser", price: 300,
                                          image: "https://api.safsafah.com/storage/products/salicylic-acid-2-solution-30ml3.jpg")
    private static let serum = product(2, "سيروم تجريبي", "Test Serum", price: 200,
                                       image: "https://api.safsafah.com/storage/products/dr-althea-345-relief-cream-50ml7.jpg")

    private static func product(_ id: Int, _ nameAr: String, _ nameEn: String, price: Int, image: String) -> String {
        """
        {"id":\(id),"nameAr":"\(nameAr)","nameEn":"\(nameEn)","price":\(price),"inStock":true,"image":"\(image)",
         "slugAr":"p\(id)","slugEn":"p\(id)","descriptionAr":"وصف","descriptionEn":"Description"}
        """
    }

    private static let order = #"{"id":4242,"total":350,"subtotal":300,"shipping":50}"#

    private static let routine = """
    {"id":1,"nameAr":"روتين تجريبي","nameEn":"Test Routine","slugAr":"test-routine","slugEn":"test-routine",
     "target":"skin","stepsCount":2,"totalPrice":500,
     "steps":[{"position":1,"period":"am","product":\(cleanser)},{"position":2,"period":"pm","product":\(serum)}]}
    """
}
#endif

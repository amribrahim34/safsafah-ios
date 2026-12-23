import Foundation

/// The delivery details typed at checkout, and which of them are wrong.
public struct DeliveryForm: Equatable, Sendable {
    public var name = ""
    public var address = ""
    public var phone = ""
    public var notes = ""

    public var nameError = false
    public var addressError = false
    public var phoneError = false

    public init(name: String = "", phone: String = "") {
        self.name = name
        self.phone = phone
    }

    // Each field is checked again as it changes.
    public mutating func setName(_ value: String) {
        name = value
        nameError = value.isBlank
    }

    public mutating func setAddress(_ value: String) {
        address = value
        addressError = value.isEmpty
    }

    public mutating func setPhone(_ value: String) {
        phone = value
        phoneError = !isEgyptMobile(value)
    }

    /// Marks every wrong field; true when the order can be sent.
    public mutating func validate() -> Bool {
        setName(name)
        setAddress(address)
        setPhone(phone)
        return !nameError && !addressError && !phoneError
    }
}

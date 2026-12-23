import Foundation

/// The message to show for what is missing, or nil when the form can be sent.
public func loginProblem(identifier: String, password: String) -> String? {
    if identifier.isBlank {
        return L("اكتبي بريدك الإلكتروني أو رقم الموبايل.", "Please enter your email or mobile number.")
    }
    if password.isBlank { return L("اكتبي كلمة المرور.", "Please enter your password.") }
    return nil
}

public func registerProblem(name: String, email: String, phone: String, password: String) -> String? {
    if name.isBlank { return L("اكتبي اسمك.", "Please enter your name.") }
    if !email.contains("@") { return L("اكتبي بريد إلكتروني صحيح.", "Please enter a valid email address.") }
    if phone.isBlank { return L("اكتبي رقم الموبايل.", "Please enter your mobile number.") }
    if password.count < 6 { return L("كلمة المرور لازم 6 حروف على الأقل.", "Password must be at least 6 characters.") }
    return nil
}

public final class AuthRepository {
    private let api: APIClient
    private let session: SessionManager

    public init(api: APIClient, session: SessionManager) {
        self.api = api
        self.session = session
    }

    public func login(identifier: String, password: String) async throws {
        let id = identifier.trimmed
        let body = id.contains("@") ? LoginRequestDTO(email: id, password: password)
                                    : LoginRequestDTO(mobile: id, password: password)
        try start(await api.login(body))
    }

    public func register(name: String, email: String, phone: String, password: String) async throws {
        try start(await api.register(RegisterRequestDTO(
            name: name.trimmed, email: email.trimmed, phone: phone.trimmed, password: password
        )))
    }

    public func logout() { session.clear() }

    private func start(_ response: AuthResponseDTO) throws {
        guard let token = response.token, let user = response.user else { throw APIError.invalidResponse }
        session.save(token: token, user: user.toModel())
    }
}

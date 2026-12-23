import SafsafahCore

/// What to tell the shopper about a failed request.
func userMessage(_ error: Error) -> String {
    ((error as? APIError) ?? .invalidResponse).userMessage
}

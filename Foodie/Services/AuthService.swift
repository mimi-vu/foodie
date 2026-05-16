import Foundation

enum AuthError: LocalizedError {
    case offline
    case http(Int, String)
    case decode
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .offline:
            return "We can't reach Foodie right now. Check your connection."
        case .http(_, let message):
            return message
        case .decode:
            return "We got an unexpected response from the server."
        case .network(let err):
            return err.localizedDescription
        }
    }
}

/// Concrete API client for /v1/auth/* endpoints + /me.
/// Stateless — token storage is handled by `AuthStore`.
final class AuthService {
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        self.decoder = d
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        self.encoder = e
    }

    func signup(email: String, password: String, displayName: String) async throws -> TokenResponse {
        let body: [String: String] = [
            "email": email, "password": password, "display_name": displayName,
        ]
        return try await post(path: "/v1/auth/signup", body: body)
    }

    func login(email: String, password: String) async throws -> TokenResponse {
        let body: [String: String] = ["email": email, "password": password]
        return try await post(path: "/v1/auth/login", body: body)
    }

    func refresh(refreshToken: String) async throws -> TokenResponse {
        let body: [String: String] = ["refresh_token": refreshToken]
        return try await post(path: "/v1/auth/refresh", body: body)
    }

    func me(accessToken: String) async throws -> User {
        var req = URLRequest(url: baseURL.appendingPathComponent("v1/auth/me"))
        req.httpMethod = "GET"
        req.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await call(req)
        try ensureOK(data: data, response: response)
        do {
            return try decoder.decode(User.self, from: data)
        } catch {
            throw AuthError.decode
        }
    }

    // MARK: - Helpers

    private func post<T: Decodable>(path: String, body: [String: Any]) async throws -> T {
        var req = URLRequest(url: baseURL.appendingPathComponent(path))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await call(req)
        try ensureOK(data: data, response: response)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw AuthError.decode
        }
    }

    private func call(_ req: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(for: req)
        } catch {
            throw AuthError.network(error)
        }
    }

    private func ensureOK(data: Data, response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else {
            throw AuthError.http(0, "Invalid response")
        }
        if (200..<300).contains(http.statusCode) { return }
        let message = parseError(data: data) ?? "Request failed (\(http.statusCode))"
        throw AuthError.http(http.statusCode, message)
    }

    private func parseError(data: Data) -> String? {
        if let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let detail = obj["detail"] as? String { return detail }
            if let detailArray = obj["detail"] as? [[String: Any]],
               let first = detailArray.first,
               let msg = first["msg"] as? String { return msg }
        }
        return nil
    }
}

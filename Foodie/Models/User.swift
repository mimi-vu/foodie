import Foundation

struct User: Codable, Equatable, Identifiable {
    let id: String
    let email: String
    let displayName: String
    let accountType: AccountType
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case displayName = "display_name"
        case accountType = "account_type"
        case createdAt = "created_at"
    }
}

enum AccountType: String, Codable {
    case user
    case business
}

struct TokenResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let tokenType: String
    let expiresIn: Int

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case tokenType = "token_type"
        case expiresIn = "expires_in"
    }
}

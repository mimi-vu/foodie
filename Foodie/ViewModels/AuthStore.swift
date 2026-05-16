import Foundation
import SwiftUI

/// Owns auth state for the app:
/// - persists tokens + cached user to Keychain
/// - exposes `currentUser` to SwiftUI views
/// - works in two modes:
///     * online (a real backend URL is configured) — talks to the Foodie API
///     * offline (no backend) — keeps an in-memory account so the heart /
///       saved flows still work end-to-end as a local demo
@MainActor
final class AuthStore: ObservableObject {
    @Published private(set) var currentUser: User?
    @Published private(set) var isLoading = false
    @Published var lastError: String?

    private let service: AuthService?
    private(set) var accessToken: String?
    private var refreshToken: String?

    /// Local-only fallback so the demo works without a backend.
    private var localAccounts: [String: LocalAccount] = [:]
    private struct LocalAccount {
        let user: User
        let password: String
    }

    init() {
        if let url = BackendConfig.baseURL {
            self.service = AuthService(baseURL: url)
        } else {
            self.service = nil
        }
        loadFromKeychain()
    }

    // MARK: - Public API

    var isLoggedIn: Bool { currentUser != nil }
    var isOnline: Bool { service != nil }

    func signup(email: String, password: String, displayName: String) async {
        await perform { [weak self] in
            guard let self else { return }
            let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if let service = self.service {
                let tokens = try await service.signup(
                    email: trimmed, password: password, displayName: displayName
                )
                self.applyTokens(tokens)
                let user = try await service.me(accessToken: tokens.accessToken)
                self.applyUser(user)
            } else {
                try self.localSignup(
                    email: trimmed, password: password, displayName: displayName
                )
            }
        }
    }

    func login(email: String, password: String) async {
        await perform { [weak self] in
            guard let self else { return }
            let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if let service = self.service {
                let tokens = try await service.login(email: trimmed, password: password)
                self.applyTokens(tokens)
                let user = try await service.me(accessToken: tokens.accessToken)
                self.applyUser(user)
            } else {
                try self.localLogin(email: trimmed, password: password)
            }
        }
    }

    func logout() {
        accessToken = nil
        refreshToken = nil
        currentUser = nil
        Keychain.clearAll()
    }

    /// Hydrate the user (refresh from server if we have tokens).
    func bootstrap() async {
        guard let service, let token = accessToken else { return }
        do {
            let user = try await service.me(accessToken: token)
            applyUser(user)
        } catch {
            // If access token expired, try refresh.
            if let refresh = refreshToken {
                do {
                    let tokens = try await service.refresh(refreshToken: refresh)
                    applyTokens(tokens)
                    let user = try await service.me(accessToken: tokens.accessToken)
                    applyUser(user)
                } catch {
                    logout()
                }
            } else {
                logout()
            }
        }
    }

    // MARK: - Internals

    private func perform(_ action: @escaping () async throws -> Void) async {
        lastError = nil
        isLoading = true
        defer { isLoading = false }
        do {
            try await action()
        } catch let err as AuthError {
            lastError = err.errorDescription
        } catch {
            lastError = error.localizedDescription
        }
    }

    private func applyTokens(_ tokens: TokenResponse) {
        accessToken = tokens.accessToken
        refreshToken = tokens.refreshToken
        Keychain.set(tokens.accessToken, for: .accessToken)
        Keychain.set(tokens.refreshToken, for: .refreshToken)
    }

    private func applyUser(_ user: User) {
        currentUser = user
        if let data = try? JSONEncoder.iso8601.encode(user),
           let s = String(data: data, encoding: .utf8) {
            Keychain.set(s, for: .userJSON)
        }
    }

    private func loadFromKeychain() {
        accessToken = Keychain.get(.accessToken)
        refreshToken = Keychain.get(.refreshToken)
        if let json = Keychain.get(.userJSON),
           let data = json.data(using: .utf8),
           let user = try? JSONDecoder.iso8601.decode(User.self, from: data) {
            currentUser = user
        }
    }

    // MARK: - Local-only fallback

    private func localSignup(email: String, password: String, displayName: String) throws {
        if localAccounts[email] != nil {
            throw AuthError.http(409, "An account with that email already exists.")
        }
        let user = User(
            id: "local-\(UUID().uuidString)",
            email: email,
            displayName: displayName,
            accountType: .user,
            createdAt: Date()
        )
        localAccounts[email] = LocalAccount(user: user, password: password)
        applyLocalSession(user: user)
    }

    private func localLogin(email: String, password: String) throws {
        if let account = localAccounts[email] {
            guard account.password == password else {
                throw AuthError.http(401, "Invalid email or password.")
            }
            applyLocalSession(user: account.user)
        } else if password.count >= 8 {
            // Friendly demo behaviour: any 8+ char password creates a fresh
            // local account, so reviewers can poke at the flow without first
            // signing up.
            let user = User(
                id: "local-\(UUID().uuidString)",
                email: email,
                displayName: email.split(separator: "@").first.map(String.init) ?? "Foodie",
                accountType: .user,
                createdAt: Date()
            )
            localAccounts[email] = LocalAccount(user: user, password: password)
            applyLocalSession(user: user)
        } else {
            throw AuthError.http(401, "Invalid email or password.")
        }
    }

    private func applyLocalSession(user: User) {
        // No real tokens — but we still write a marker so saved state per-user works.
        accessToken = "local"
        refreshToken = nil
        applyUser(user)
    }
}

extension JSONEncoder {
    static let iso8601: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()
}

extension JSONDecoder {
    static let iso8601: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()
}

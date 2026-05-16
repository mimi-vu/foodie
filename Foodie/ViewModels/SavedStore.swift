import Foundation
import SwiftUI

/// Tracks the set of saved place ids for the signed-in user.
///
/// Hybrid storage:
/// - When a backend is configured **and** the user is signed in, saves are
///   round-tripped to `/v1/places/{id}/save` and `/v1/me/saves/ids`.
/// - Otherwise we persist them locally (per-user-id) in `UserDefaults`,
///   keyed by `currentUser.id`. Switching accounts shows the right hearts.
///
/// Views observe `savedIDs` and call `toggle(_:)`. The store is optimistic:
/// the heart fills immediately, then we revert on failure.
@MainActor
final class SavedStore: ObservableObject {
    @Published private(set) var savedIDs: Set<String> = []
    @Published private(set) var savedPlaces: [Place] = []
    @Published private(set) var isLoading = false

    private let auth: AuthStore
    private let session: URLSession
    private let decoder: JSONDecoder

    init(auth: AuthStore, session: URLSession = .shared) {
        self.auth = auth
        self.session = session
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        self.decoder = d
        loadLocal()
    }

    // MARK: Public

    func isSaved(_ id: String) -> Bool { savedIDs.contains(id) }

    /// Toggle. If user is not logged in, throws so the caller can present login.
    func toggle(placeId: String) async throws {
        guard let user = auth.currentUser else {
            throw SavedError.notAuthenticated
        }
        let willSave = !savedIDs.contains(placeId)
        // Optimistic.
        if willSave { savedIDs.insert(placeId) } else { savedIDs.remove(placeId) }

        if let baseURL = BackendConfig.baseURL,
           let token = auth.accessToken,
           token != "local" {
            do {
                try await remoteToggle(baseURL: baseURL, token: token, placeId: placeId, save: willSave)
            } catch {
                // Revert on failure.
                if willSave { savedIDs.remove(placeId) } else { savedIDs.insert(placeId) }
                throw error
            }
        }
        persistLocal(for: user)
    }

    /// Refresh from server (or local) for the current user.
    func bootstrap() async {
        guard let user = auth.currentUser else {
            savedIDs = []
            savedPlaces = []
            return
        }
        if let baseURL = BackendConfig.baseURL,
           let token = auth.accessToken,
           token != "local" {
            isLoading = true
            defer { isLoading = false }
            do {
                let ids = try await remoteFetchIDs(baseURL: baseURL, token: token)
                savedIDs = Set(ids)
                let places = try await remoteFetchSaved(baseURL: baseURL, token: token)
                savedPlaces = places
                persistLocal(for: user)
            } catch {
                // Fall back to whatever we have locally.
                loadLocal(for: user)
            }
        } else {
            loadLocal(for: user)
        }
    }

    /// Hydrate `savedPlaces` from a known catalog (used in offline mode where
    /// we don't have a server endpoint to enumerate them).
    func hydrate(from allPlaces: [Place]) {
        let lookup = Dictionary(uniqueKeysWithValues: allPlaces.map { ($0.id, $0) })
        savedPlaces = savedIDs.compactMap { lookup[$0] }
    }

    // MARK: Local persistence

    private func defaultsKey(for userID: String) -> String {
        "app.foodie.saved.\(userID)"
    }

    private func loadLocal() {
        if let user = auth.currentUser {
            loadLocal(for: user)
        }
    }

    private func loadLocal(for user: User) {
        let raw = UserDefaults.standard.stringArray(forKey: defaultsKey(for: user.id)) ?? []
        savedIDs = Set(raw)
    }

    private func persistLocal(for user: User) {
        UserDefaults.standard.set(Array(savedIDs), forKey: defaultsKey(for: user.id))
    }

    // MARK: Remote

    private func remoteToggle(baseURL: URL, token: String, placeId: String, save: Bool) async throws {
        var req = URLRequest(url: baseURL.appendingPathComponent("v1/places/\(placeId)/save"))
        req.httpMethod = save ? "POST" : "DELETE"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (_, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw SavedError.serverError
        }
    }

    private func remoteFetchIDs(baseURL: URL, token: String) async throws -> [String] {
        var req = URLRequest(url: baseURL.appendingPathComponent("v1/me/saves/ids"))
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw SavedError.serverError
        }
        return try decoder.decode([String].self, from: data)
    }

    private func remoteFetchSaved(baseURL: URL, token: String) async throws -> [Place] {
        var req = URLRequest(url: baseURL.appendingPathComponent("v1/me/saves"))
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw SavedError.serverError
        }
        return try decoder.decode([Place].self, from: data)
    }
}

enum SavedError: LocalizedError {
    case notAuthenticated
    case serverError
    var errorDescription: String? {
        switch self {
        case .notAuthenticated: return "Sign in to save places."
        case .serverError: return "Couldn't reach Foodie. Try again."
        }
    }
}

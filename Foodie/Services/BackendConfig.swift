import Foundation

/// Where the iOS app talks to the Foodie API.
///
/// In Xcode you can override at build time with the `FOODIE_BACKEND_URL`
/// environment variable (Edit Scheme → Run → Arguments). When unset the
/// app stays in *offline mode* — auth UI still works (against an
/// in-memory mock) and saves are persisted locally so the demo never
/// looks broken.
enum BackendConfig {
    /// Reads from `Info.plist` (`FoodieBackendURL`) or env var. Returns
    /// `nil` to mean "no backend configured — run in offline-only mode".
    static var baseURL: URL? {
        if let env = ProcessInfo.processInfo.environment["FOODIE_BACKEND_URL"],
           let url = URL(string: env), env.isEmpty == false {
            return url
        }
        if let plist = Bundle.main.object(forInfoDictionaryKey: "FoodieBackendURL") as? String,
           let url = URL(string: plist), plist.isEmpty == false {
            return url
        }
        return nil
    }

    /// Convenience: did the operator wire up a real backend?
    static var isOnline: Bool { baseURL != nil }
}

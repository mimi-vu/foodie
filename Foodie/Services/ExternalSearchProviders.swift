import SwiftUI

/// Cross-platform "search elsewhere" providers used in `SearchView`.
///
/// All URLs are universal links that iOS will route to the native app when
/// installed (TikTok, Instagram, YouTube) and to the mobile web otherwise.
/// No private SDKs, no scraping — fully App-Store-safe.
enum ExternalSearchProvider: String, CaseIterable, Identifiable, Hashable {
    case tiktok
    case instagram
    case youtubeShorts
    case google

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .tiktok:         return "TikTok"
        case .instagram:      return "Instagram"
        case .youtubeShorts:  return "YouTube Shorts"
        case .google:         return "Google"
        }
    }

    var subtitle: String {
        switch self {
        case .tiktok:         return "Search videos and creators"
        case .instagram:      return "Search Reels and tagged posts"
        case .youtubeShorts:  return "Search Shorts and reviews"
        case .google:         return "Search the open web"
        }
    }

    var systemIcon: String {
        switch self {
        case .tiktok:         return "music.note"
        case .instagram:      return "camera"
        case .youtubeShorts:  return "play.rectangle"
        case .google:         return "magnifyingglass"
        }
    }

    /// Brand-accurate but desaturated to read as a single premium palette.
    var accent: Color {
        switch self {
        case .tiktok:         return Color(red: 0.02, green: 0.02, blue: 0.06)
        case .instagram:      return Color(red: 0.78, green: 0.20, blue: 0.46)
        case .youtubeShorts:  return Color(red: 0.81, green: 0.10, blue: 0.12)
        case .google:         return Color(red: 0.13, green: 0.45, blue: 0.92)
        }
    }

    func searchURL(query: String) -> URL? {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty,
              let encoded = q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
        else { return nil }

        switch self {
        case .tiktok:
            return URL(string: "https://www.tiktok.com/search?q=\(encoded)")
        case .instagram:
            return URL(string: "https://www.instagram.com/explore/search/keyword/?q=\(encoded)")
        case .youtubeShorts:
            // sp=EgIYAQ%3D%3D is the standard "Shorts only" filter param.
            return URL(string: "https://www.youtube.com/results?search_query=\(encoded)&sp=EgIYAQ%253D%253D")
        case .google:
            return URL(string: "https://www.google.com/search?q=\(encoded)")
        }
    }
}

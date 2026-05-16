import Foundation

enum ReelSource: String, Codable, Hashable {
    case tiktok
    case reels

    var label: String {
        switch self {
        case .tiktok: return "TikTok"
        case .reels: return "Instagram Reels"
        }
    }

    var iconName: String {
        switch self {
        case .tiktok: return "music.note"
        case .reels: return "camera.fill"
        }
    }
}

struct Reel: Identifiable, Codable, Hashable {
    let id: String
    let source: ReelSource
    let externalURL: URL
    let thumbnailURL: URL
    let authorHandle: String
    let authorDisplayName: String
    let caption: String
    let viewCount: Int
    let likeCount: Int
    let postedAt: Date
    /// Short LLM-extracted summary of what the creator says about the place.
    let aiSummary: String
    /// Most-praised dish IDs referenced in this reel (resolves to `Place.dishes`).
    let mentionedDishIDs: [String]

    var formattedViews: String {
        Self.compact(viewCount)
    }

    var formattedLikes: String {
        Self.compact(likeCount)
    }

    static func compact(_ n: Int) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        switch n {
        case 1_000_000...:
            return String(format: "%.1fM", Double(n) / 1_000_000)
        case 1_000...:
            return String(format: "%.1fK", Double(n) / 1_000)
        default:
            return f.string(from: NSNumber(value: n)) ?? "\(n)"
        }
    }
}

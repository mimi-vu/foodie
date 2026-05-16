import Foundation
import CoreLocation

struct Place: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let address: String
    let neighborhood: String
    let latitude: Double
    let longitude: Double
    let cuisines: [Cuisine]
    let priceTier: PriceTier
    let heroImageURL: URL
    let images: [URL]
    let rating: Double
    let socialMentions: Int
    /// Composite score 0–100 used for sorting and pin highlighting.
    let trendScore: Int
    let summary: String
    let recommendedBy: [String]
    let openingHoursToday: String
    let reels: [Reel]
    let dishes: [Dish]

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var primaryCuisine: Cuisine { cuisines.first ?? .fusion }

    var trendBadge: String? {
        switch trendScore {
        case 90...: return "Viral this week"
        case 75..<90: return "Trending"
        case 60..<75: return "Hot pick"
        default: return nil
        }
    }

    /// Subset of dishes shown most prominently across reels.
    var topDishes: [Dish] {
        dishes.sorted { $0.recommendationStrength > $1.recommendationStrength }
    }

    var topReel: Reel? {
        reels.max(by: { $0.viewCount < $1.viewCount })
    }
}

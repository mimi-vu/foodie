import Foundation
import CoreLocation

struct PlacesQuery {
    var center: CLLocationCoordinate2D?
    var radiusKm: Double?
    var cuisines: Set<Cuisine> = []
    var priceTiers: Set<PriceTier> = []
    var minTrendScore: Int = 0
    var sort: SortOrder = .trending

    enum SortOrder: String, CaseIterable, Identifiable {
        case trending, rating, distance, mentions
        var id: String { rawValue }
        var label: String {
            switch self {
            case .trending: return "Trending"
            case .rating: return "Rating"
            case .distance: return "Distance"
            case .mentions: return "Most filmed"
            }
        }
    }
}

protocol PlacesService {
    func fetchPlaces(query: PlacesQuery) async throws -> [Place]
    func fetchPlace(id: String) async throws -> Place
}

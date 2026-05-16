import Foundation
import CoreLocation

enum MockServiceError: Error, LocalizedError {
    case missingResource
    case decoding(Error)
    case notFound(String)

    var errorDescription: String? {
        switch self {
        case .missingResource: return "mock_places.json not found in bundle."
        case .decoding(let e): return "Failed to decode mock data: \(e.localizedDescription)"
        case .notFound(let id): return "Place \(id) not found."
        }
    }
}

final class MockPlacesService: PlacesService {
    private let cache: [Place]

    init(bundle: Bundle = .main) throws {
        guard let url = bundle.url(forResource: "mock_places", withExtension: "json") else {
            throw MockServiceError.missingResource
        }
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            self.cache = try decoder.decode([Place].self, from: data)
        } catch {
            throw MockServiceError.decoding(error)
        }
    }

    func fetchPlaces(query: PlacesQuery) async throws -> [Place] {
        try? await Task.sleep(nanoseconds: 120_000_000)

        var results = cache.filter { place in
            if !query.cuisines.isEmpty,
               place.cuisines.allSatisfy({ !query.cuisines.contains($0) }) {
                return false
            }
            if !query.priceTiers.isEmpty, !query.priceTiers.contains(place.priceTier) {
                return false
            }
            if place.trendScore < query.minTrendScore {
                return false
            }
            if let center = query.center, let radius = query.radiusKm {
                let placeLoc = CLLocation(latitude: place.latitude, longitude: place.longitude)
                let centerLoc = CLLocation(latitude: center.latitude, longitude: center.longitude)
                if placeLoc.distance(from: centerLoc) / 1000 > radius {
                    return false
                }
            }
            return true
        }

        switch query.sort {
        case .trending:
            results.sort { $0.trendScore > $1.trendScore }
        case .rating:
            results.sort { $0.rating > $1.rating }
        case .mentions:
            results.sort { $0.socialMentions > $1.socialMentions }
        case .distance:
            if let center = query.center {
                let centerLoc = CLLocation(latitude: center.latitude, longitude: center.longitude)
                results.sort {
                    let a = CLLocation(latitude: $0.latitude, longitude: $0.longitude).distance(from: centerLoc)
                    let b = CLLocation(latitude: $1.latitude, longitude: $1.longitude).distance(from: centerLoc)
                    return a < b
                }
            }
        }
        return results
    }

    func fetchPlace(id: String) async throws -> Place {
        guard let p = cache.first(where: { $0.id == id }) else {
            throw MockServiceError.notFound(id)
        }
        return p
    }
}

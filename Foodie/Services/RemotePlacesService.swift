import Foundation
import CoreLocation

/// Stub for the real backend. Wire up your base URL once the Python ingestion
/// pipeline (see `backend/`) is serving `/v1/places` and `/v1/places/{id}`.
final class RemotePlacesService: PlacesService {
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder

    init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        self.decoder = d
    }

    func fetchPlaces(query: PlacesQuery) async throws -> [Place] {
        var components = URLComponents(url: baseURL.appendingPathComponent("v1/places"),
                                       resolvingAgainstBaseURL: false)!
        var items: [URLQueryItem] = []
        if let c = query.center {
            items.append(.init(name: "lat", value: "\(c.latitude)"))
            items.append(.init(name: "lng", value: "\(c.longitude)"))
        }
        if let r = query.radiusKm { items.append(.init(name: "radius_km", value: "\(r)")) }
        if !query.cuisines.isEmpty {
            items.append(.init(name: "cuisines",
                               value: query.cuisines.map(\.rawValue).joined(separator: ",")))
        }
        if !query.priceTiers.isEmpty {
            items.append(.init(name: "price",
                               value: query.priceTiers.map { String($0.rawValue) }.joined(separator: ",")))
        }
        if query.minTrendScore > 0 {
            items.append(.init(name: "min_trend", value: "\(query.minTrendScore)"))
        }
        items.append(.init(name: "sort", value: query.sort.rawValue))
        components.queryItems = items

        let (data, _) = try await session.data(from: components.url!)
        return try decoder.decode([Place].self, from: data)
    }

    func fetchPlace(id: String) async throws -> Place {
        let url = baseURL.appendingPathComponent("v1/places/\(id)")
        let (data, _) = try await session.data(from: url)
        return try decoder.decode(Place.self, from: data)
    }
}

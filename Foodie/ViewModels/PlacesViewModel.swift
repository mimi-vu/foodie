import Foundation
import CoreLocation
import MapKit
import SwiftUI
import Combine

@MainActor
final class PlacesViewModel: ObservableObject {
    @Published private(set) var allPlaces: [Place] = []
    @Published private(set) var visiblePlaces: [Place] = []
    @Published var query = PlacesQuery() { didSet { applyFilters() } }
    @Published var searchText: String = "" { didSet { applyFilters() } }
    @Published var selectedPlace: Place?
    @Published var cameraPosition: MapCameraPosition
    @Published var isLoading = false
    @Published var errorMessage: String?

    /// Region currently being shown by the map. Updated by `FoodieMapView`
    /// as the user pans / zooms.
    @Published private(set) var pendingMapRegion: MKCoordinateRegion?
    /// Region the user has explicitly asked us to search by tapping
    /// "Search this area". When non-nil, filtering restricts results
    /// to places inside this region.
    @Published private(set) var searchedRegion: MKCoordinateRegion?

    private let service: PlacesService

    static let sydneyCenter = CLLocationCoordinate2D(latitude: -33.8868, longitude: 151.2093)

    init(service: PlacesService) {
        self.service = service
        self.cameraPosition = .region(
            MKCoordinateRegion(
                center: Self.sydneyCenter,
                span: MKCoordinateSpan(latitudeDelta: 0.12, longitudeDelta: 0.12)
            )
        )
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            allPlaces = try await service.fetchPlaces(query: PlacesQuery())
            applyFilters()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func applyFilters() {
        var filtered = allPlaces.filter { place in
            if !query.cuisines.isEmpty,
               place.cuisines.allSatisfy({ !query.cuisines.contains($0) }) {
                return false
            }
            if !query.priceTiers.isEmpty, !query.priceTiers.contains(place.priceTier) {
                return false
            }
            if place.trendScore < query.minTrendScore { return false }
            if !searchText.isEmpty, !matches(place, query: searchText) { return false }
            if let region = searchedRegion, !region.contains(place.coordinate) { return false }
            return true
        }
        switch query.sort {
        case .trending: filtered.sort { $0.trendScore > $1.trendScore }
        case .rating:   filtered.sort { $0.rating > $1.rating }
        case .mentions: filtered.sort { $0.socialMentions > $1.socialMentions }
        case .distance:
            let center = query.center ?? Self.sydneyCenter
            let centerLoc = CLLocation(latitude: center.latitude, longitude: center.longitude)
            filtered.sort {
                CLLocation(latitude: $0.latitude, longitude: $0.longitude).distance(from: centerLoc)
                <
                CLLocation(latitude: $1.latitude, longitude: $1.longitude).distance(from: centerLoc)
            }
        }
        visiblePlaces = filtered
    }

    // MARK: - Search

    func matches(_ place: Place, query: String) -> Bool {
        let q = query.lowercased()
        if place.name.lowercased().contains(q) { return true }
        if place.neighborhood.lowercased().contains(q) { return true }
        if place.summary.lowercased().contains(q) { return true }
        if place.cuisines.contains(where: { $0.label.lowercased().contains(q) }) { return true }
        if place.dishes.contains(where: { $0.name.lowercased().contains(q) }) { return true }
        if place.reels.contains(where: {
            $0.caption.lowercased().contains(q)
                || $0.aiSummary.lowercased().contains(q)
                || $0.authorHandle.lowercased().contains(q)
        }) { return true }
        return false
    }

    func searchResults(for text: String) -> [Place] {
        guard !text.isEmpty else { return [] }
        return allPlaces.filter { matches($0, query: text) }
    }

    func matchingReels(for text: String) -> [(place: Place, reel: Reel)] {
        guard !text.isEmpty else { return [] }
        let q = text.lowercased()
        return allPlaces.flatMap { place in
            place.reels
                .filter {
                    $0.caption.lowercased().contains(q)
                        || $0.aiSummary.lowercased().contains(q)
                        || $0.authorHandle.lowercased().contains(q)
                        || place.name.lowercased().contains(q)
                        || place.cuisines.contains(where: { $0.label.lowercased().contains(q) })
                }
                .map { (place, $0) }
        }
        .sorted { $0.reel.viewCount > $1.reel.viewCount }
    }

    // MARK: - Curated buckets used by the home carousels

    var trending: [Place] {
        visiblePlaces.sorted { $0.trendScore > $1.trendScore }
    }

    var mostFilmed: [Place] {
        visiblePlaces.sorted { $0.socialMentions > $1.socialMentions }
    }

    var quickBites: [Place] {
        visiblePlaces.filter { $0.priceTier.rawValue <= 2 }
            .sorted { $0.trendScore > $1.trendScore }
    }

    var dateNight: [Place] {
        visiblePlaces.filter { $0.priceTier.rawValue >= 3 || $0.rating >= 4.7 }
            .sorted { $0.rating > $1.rating }
    }

    var newThisWeek: [Place] {
        visiblePlaces.sorted { $0.trendScore > $1.trendScore }.prefix(6).map { $0 }
    }

    // MARK: - Suggested queries (popular searches)

    var suggestedQueries: [String] {
        ["pizza", "ramen", "brunch", "khao soi", "oysters", "pho", "natural wine", "tacos", "soft serve"]
    }

    // MARK: - Mutations

    func toggle(cuisine: Cuisine) {
        if query.cuisines.contains(cuisine) {
            query.cuisines.remove(cuisine)
        } else {
            query.cuisines.insert(cuisine)
        }
    }

    func toggle(price: PriceTier) {
        if query.priceTiers.contains(price) {
            query.priceTiers.remove(price)
        } else {
            query.priceTiers.insert(price)
        }
    }

    func clearFilters() {
        query = PlacesQuery()
    }

    func select(_ place: Place) {
        selectedPlace = place
        cameraPosition = .region(
            MKCoordinateRegion(
                center: place.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
            )
        )
    }

    // MARK: - "Search this area"

    /// Called by `FoodieMapView` whenever the map camera finishes moving.
    func mapCameraDidChange(to region: MKCoordinateRegion) {
        pendingMapRegion = region
    }

    /// True when the map has moved far enough from the last searched
    /// region (or from the initial Sydney camera) that a fresh
    /// "Search this area" pass would surface different results.
    var shouldOfferAreaSearch: Bool {
        guard let pending = pendingMapRegion else { return false }
        let baseline = searchedRegion ?? MKCoordinateRegion(
            center: Self.sydneyCenter,
            span: MKCoordinateSpan(latitudeDelta: 0.12, longitudeDelta: 0.12)
        )
        let pendingCenter = CLLocation(latitude: pending.center.latitude,
                                       longitude: pending.center.longitude)
        let baselineCenter = CLLocation(latitude: baseline.center.latitude,
                                        longitude: baseline.center.longitude)
        let distance = pendingCenter.distance(from: baselineCenter)
        // Allow ~25% of the visible span before we surface the pill.
        let panThreshold = max(250, baseline.span.latitudeDelta * 111_000 * 0.25)
        if distance >= panThreshold { return true }
        let zoomDelta = abs(pending.span.latitudeDelta - baseline.span.latitudeDelta)
            / max(baseline.span.latitudeDelta, 0.0001)
        return zoomDelta >= 0.4
    }

    /// Commits the currently visible map area as the active search region.
    func searchInVisibleArea() {
        guard let pending = pendingMapRegion else { return }
        searchedRegion = pending
        query.center = pending.center
        applyFilters()
    }

    /// Removes the area constraint and shows the full data set again.
    func clearAreaSearch() {
        searchedRegion = nil
        applyFilters()
    }

    // MARK: - Reel feed

    /// One item per reel across every loaded place, sorted by view count.
    /// Powers the vertical TikTok-style scroll feed.
    var reelFeedItems: [ReelFeedItem] {
        let pool = visiblePlaces.isEmpty ? allPlaces : visiblePlaces
        return pool.flatMap { place in
            place.reels.map { ReelFeedItem(reel: $0, place: place) }
        }
        .sorted { $0.reel.viewCount > $1.reel.viewCount }
    }
}

struct ReelFeedItem: Identifiable, Hashable {
    let reel: Reel
    let place: Place

    var id: String { "\(place.id)::\(reel.id)" }
}

private extension MKCoordinateRegion {
    func contains(_ coordinate: CLLocationCoordinate2D) -> Bool {
        let dLat = abs(coordinate.latitude - center.latitude)
        let dLng = abs(coordinate.longitude - center.longitude)
        return dLat <= span.latitudeDelta / 2 && dLng <= span.longitudeDelta / 2
    }
}

import SwiftUI

@main
struct FoodieApp: App {
    @StateObject private var viewModel: PlacesViewModel
    @StateObject private var auth: AuthStore
    @StateObject private var saved: SavedStore

    init() {
        let vm: PlacesViewModel
        do {
            let service = try MockPlacesService()
            vm = PlacesViewModel(service: service)
        } catch {
            assertionFailure("Failed to load mock data: \(error)")
            vm = PlacesViewModel(service: EmptyPlacesService())
        }
        let authStore = AuthStore()
        let savedStore = SavedStore(auth: authStore)
        _viewModel = StateObject(wrappedValue: vm)
        _auth = StateObject(wrappedValue: authStore)
        _saved = StateObject(wrappedValue: savedStore)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .environmentObject(auth)
                .environmentObject(saved)
                .task {
                    await viewModel.load()
                    await auth.bootstrap()
                    await saved.bootstrap()
                }
                .onChange(of: auth.currentUser) { _, _ in
                    Task { await saved.bootstrap() }
                }
                .tint(.primary)
        }
    }
}

private final class EmptyPlacesService: PlacesService {
    func fetchPlaces(query: PlacesQuery) async throws -> [Place] { [] }
    func fetchPlace(id: String) async throws -> Place {
        throw NSError(domain: "Foodie.Empty", code: -1)
    }
}

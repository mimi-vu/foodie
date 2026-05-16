import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: PlacesViewModel
    @EnvironmentObject private var auth: AuthStore
    @EnvironmentObject private var saved: SavedStore
    @State private var detent: BottomSheet<AnyView>.Detent = .half
    @State private var detailPlace: Place?
    @State private var showSearch = false
    @State private var showFilters = false
    @State private var showAccount = false
    @State private var showAuth = false
    @State private var hubTab: HubTab = .map

    private enum HubTab: Hashable {
        case map
        case reels
    }

    private var activeFilterCount: Int {
        viewModel.query.cuisines.count
            + viewModel.query.priceTiers.count
            + (viewModel.query.minTrendScore > 0 ? 1 : 0)
    }

    var body: some View {
        Group {
            switch hubTab {
            case .map:
                mapHome
            case .reels:
                ReelFeedView(onCloseToMap: {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        hubTab = .map
                    }
                })
                .environmentObject(viewModel)
                .environmentObject(saved)
                .environmentObject(auth)
            }
        }
        .animation(.easeInOut(duration: 0.22), value: hubTab)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            hubBottomBar
        }
        .sheet(item: $detailPlace) { place in
            PlaceDetailView(place: place)
                .environmentObject(saved)
                .environmentObject(auth)
        }
        .sheet(isPresented: $showFilters) {
            FilterSheet(viewModel: viewModel)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showAccount) {
            AccountView()
                .environmentObject(auth)
                .environmentObject(saved)
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $showAuth) {
            AuthView()
                .environmentObject(auth)
        }
        .fullScreenCover(isPresented: $showSearch) {
            SearchView()
                .environmentObject(viewModel)
                .environmentObject(saved)
                .environmentObject(auth)
        }
        .onChange(of: viewModel.selectedPlace) { _, newValue in
            guard let p = newValue else { return }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                detent = .peek
            }
            detailPlace = p
        }
    }

    /// Map + draggable bottom sheet (Explore tab).
    private var mapHome: some View {
        ZStack(alignment: .top) {
            FoodieMapView(viewModel: viewModel)
                .ignoresSafeArea()

            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    topSearchBar
                    accountButton
                }

                if viewModel.shouldOfferAreaSearch {
                    searchThisAreaPill
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .animation(.spring(response: 0.4, dampingFraction: 0.85),
                       value: viewModel.shouldOfferAreaSearch)

            BottomSheet(detent: $detent) {
                AnyView(sheetContent)
            }
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private var hubBottomBar: some View {
        HStack(spacing: 4) {
            hubBarButton(tab: .map, title: "Explore", systemImage: "map.fill")
            hubBarButton(tab: .reels, title: "Reels", systemImage: "play.rectangle.fill")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .padding(.bottom, 4)
        .background(.regularMaterial)
        .overlay(alignment: .top) {
            Divider()
        }
    }

    private func hubBarButton(tab: HubTab, title: String, systemImage: String) -> some View {
        let selected = hubTab == tab
        return Button {
            withAnimation(.easeInOut(duration: 0.22)) {
                hubTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 20, weight: .semibold))
                Text(title)
                    .font(.system(size: 10, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .foregroundStyle(selected ? Color.primary : Color.secondary)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(selected ? Color.primary.opacity(0.10) : Color.clear)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? [.isSelected] : [])
    }

    private var searchThisAreaPill: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                viewModel.searchInVisibleArea()
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 13, weight: .bold))
                Text("Search this area")
                    .font(.system(size: 14, weight: .semibold))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.black, in: Capsule())
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.18), radius: 12, y: 4)
        }
        .buttonStyle(.plain)
    }

    private var accountButton: some View {
        Button {
            if auth.isLoggedIn {
                showAccount = true
            } else {
                showAuth = true
            }
        } label: {
            ZStack {
                if let user = auth.currentUser {
                    Text(initials(for: user.displayName))
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.black, in: Circle())
                } else {
                    Image(systemName: "person")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                        .background(.background, in: Circle())
                        .overlay(Circle().stroke(Color.black.opacity(0.08)))
                }
            }
            .shadow(color: .black.opacity(0.10), radius: 12, y: 4)
        }
        .buttonStyle(.plain)
    }

    private func initials(for name: String) -> String {
        let parts = name.split(separator: " ").prefix(2)
        return parts.compactMap { $0.first }.map(String.init).joined().uppercased()
    }

    // MARK: Top search bar

    private var topSearchBar: some View {
        HStack(spacing: 0) {
            Button {
                showSearch = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.primary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Search trending eats")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.primary)
                        Text("Sydney  ·  any cuisine  ·  any price")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 4)
                }
                .padding(.leading, 16)
                .padding(.trailing, 8)
                .padding(.vertical, 11)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Rectangle()
                .fill(Color.black.opacity(0.08))
                .frame(width: 1, height: 28)

            Button {
                showFilters = true
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 52, height: 44)

                    if activeFilterCount > 0 {
                        Text("\(activeFilterCount)")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(.white)
                            .frame(minWidth: 16, minHeight: 16)
                            .padding(.horizontal, 3)
                            .background(Color.black, in: Capsule())
                            .overlay(Capsule().stroke(Color.white, lineWidth: 1.5))
                            .offset(x: -8, y: 6)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .background(.background, in: Capsule())
        .overlay(Capsule().stroke(Color.black.opacity(0.08)))
        .shadow(color: .black.opacity(0.10), radius: 12, y: 4)
    }

    // MARK: Sheet content (Uber-Eats-style scroll of horizontal carousels)

    @ViewBuilder
    private var sheetContent: some View {
        if viewModel.isLoading && viewModel.allPlaces.isEmpty {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.visiblePlaces.isEmpty {
            emptyState
        } else {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 24) {
                    sheetHeader

                    PlaceCarousel(
                        title: "Trending in Sydney",
                        subtitle: "On everyone's grid this week",
                        places: viewModel.trending,
                        onSelect: handleSelect,
                        onRequiresAuth: { showAuth = true }
                    )

                    if !viewModel.mostFilmed.isEmpty {
                        PlaceCarousel(
                            title: "Most filmed",
                            subtitle: "Stacked with creator coverage",
                            places: viewModel.mostFilmed,
                            onSelect: handleSelect,
                            onRequiresAuth: { showAuth = true }
                        )
                    }

                    if !viewModel.quickBites.isEmpty {
                        PlaceCarousel(
                            title: "Quick bites",
                            subtitle: "Under $20, in and out",
                            places: viewModel.quickBites,
                            onSelect: handleSelect,
                            onRequiresAuth: { showAuth = true }
                        )
                    }

                    if !viewModel.dateNight.isEmpty {
                        PlaceCarousel(
                            title: "Date night",
                            subtitle: "Highly rated, low-lit",
                            places: viewModel.dateNight,
                            onSelect: handleSelect,
                            onRequiresAuth: { showAuth = true }
                        )
                    }

                    allRestaurantsSection
                }
                .padding(.vertical, 4)
                .padding(.bottom, 100)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var sheetHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sydney")
                        .font(.system(size: 22, weight: .bold))
                    Text("\(viewModel.visiblePlaces.count) places  ·  curated from TikTok, Reels and Shorts")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    showSearch = true
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 14, weight: .semibold))
                        .padding(10)
                        .background(Color(.secondarySystemBackground), in: Circle())
                        .foregroundStyle(.primary)
                }
            }

            if viewModel.searchedRegion != nil {
                HStack(spacing: 8) {
                    Image(systemName: "scope")
                        .font(.system(size: 11, weight: .bold))
                    Text("Searching this area")
                        .font(.system(size: 12, weight: .semibold))
                    Spacer()
                    Button {
                        withAnimation { viewModel.clearAreaSearch() }
                    } label: {
                        Text("Clear")
                            .font(.system(size: 12, weight: .semibold))
                            .underline()
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Color(.secondarySystemBackground),
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .foregroundStyle(.primary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
    }

    private var allRestaurantsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("All restaurants")
                    .font(.system(size: 19, weight: .bold))
                Spacer()
                Text("\(viewModel.visiblePlaces.count)")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)

            VStack(spacing: 22) {
                ForEach(viewModel.visiblePlaces) { place in
                    Button {
                        handleSelect(place)
                    } label: {
                        PlaceCard(place: place, onRequiresAuth: { showAuth = true })
                            .padding(.horizontal, 20)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("No places match these filters")
                .font(.system(size: 16, weight: .semibold))
            Text("Try clearing some filters or zooming out.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
            Button("Clear filters") { viewModel.clearFilters() }
                .buttonStyle(.borderedProminent)
                .tint(.black)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }

    private func handleSelect(_ place: Place) {
        viewModel.select(place)
        detailPlace = place
    }
}

#Preview {
    let vm: PlacesViewModel = {
        do {
            let s = try MockPlacesService()
            return PlacesViewModel(service: s)
        } catch {
            return PlacesViewModel(service: PreviewEmptyService())
        }
    }()
    let auth = AuthStore()
    let saved = SavedStore(auth: auth)
    return ContentView()
        .environmentObject(vm)
        .environmentObject(auth)
        .environmentObject(saved)
        .task { await vm.load() }
}

private final class PreviewEmptyService: PlacesService {
    func fetchPlaces(query: PlacesQuery) async throws -> [Place] { [] }
    func fetchPlace(id: String) async throws -> Place {
        throw NSError(domain: "x", code: -1)
    }
}

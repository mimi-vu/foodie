import SwiftUI

struct SavedPlacesView: View {
    @EnvironmentObject private var saved: SavedStore
    @EnvironmentObject private var places: PlacesViewModel

    @State private var detailPlace: Place?

    private var displayed: [Place] {
        if !saved.savedPlaces.isEmpty { return saved.savedPlaces }
        // Offline mode: hydrate from the local catalog.
        let lookup = Dictionary(uniqueKeysWithValues: places.allPlaces.map { ($0.id, $0) })
        return saved.savedIDs.compactMap { lookup[$0] }
    }

    var body: some View {
        Group {
            if displayed.isEmpty {
                empty
            } else {
                ScrollView {
                    LazyVStack(spacing: 22) {
                        ForEach(displayed) { place in
                            Button {
                                detailPlace = place
                            } label: {
                                PlaceCard(place: place)
                                    .padding(.horizontal, 16)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 16)
                }
            }
        }
        .navigationTitle("Saved")
        .navigationBarTitleDisplayMode(.inline)
        .task { await saved.bootstrap() }
        .sheet(item: $detailPlace) { p in
            PlaceDetailView(place: p)
                .environmentObject(saved)
        }
    }

    private var empty: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "heart")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("Nothing saved yet")
                .font(.system(size: 18, weight: .bold))
            Text("Tap the heart on any place to keep it for later.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(40)
    }
}

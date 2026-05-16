import SwiftUI
import MapKit

struct PlaceDetailView: View {
    let place: Place
    @Environment(\.dismiss) private var dismiss
    @State private var selectedReel: Reel?
    @State private var showAuth = false
    @EnvironmentObject private var saved: SavedStore
    @EnvironmentObject private var auth: AuthStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    heroCarousel

                    VStack(alignment: .leading, spacing: 16) {
                        header
                        Divider()
                        if let badge = place.trendBadge {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color.black)
                                    .frame(width: 6, height: 6)
                                Text(badge.uppercased())
                                    .font(.system(size: 11, weight: .heavy))
                                    .tracking(1.2)
                                    .foregroundStyle(.primary)
                                Spacer()
                            }
                        }
                        Text(place.summary)
                            .font(.system(size: 15))
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)

                        recommendedBy
                        Divider()
                        reelsSection
                        Divider()
                        dishesSection
                        Divider()
                        infoSection
                        Divider()
                        mapSection
                    }
                    .padding(20)
                }
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .ignoresSafeArea(edges: .top)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .padding(8)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HeartButton(placeID: place.id, style: .overlay) {
                        showAuth = true
                    }
                    .padding(2)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 14, weight: .bold))
                            .padding(8)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedReel) { reel in
                ReelPlayerView(reel: reel)
            }
            .sheet(isPresented: $showAuth) {
                AuthView()
                    .environmentObject(auth)
            }
        }
    }

    private var heroCarousel: some View {
        TabView {
            ForEach([place.heroImageURL] + place.images, id: \.self) { url in
                AsyncImageWithPlaceholder(url: url)
                    .clipped()
            }
        }
        .tabViewStyle(.page)
        .frame(height: 360)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(place.name)
                .font(.system(size: 24, weight: .bold))
            HStack(spacing: 8) {
                Image(systemName: "star.fill")
                    .font(.system(size: 12))
                Text(String(format: "%.1f", place.rating))
                    .font(.subheadline.weight(.semibold))
                Text("·")
                    .foregroundStyle(.secondary)
                Text("\(place.socialMentions) social mentions")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text("\(place.cuisines.map(\.label).joined(separator: " · "))  ·  \(place.priceTier.symbol)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var recommendedBy: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recommended by")
                .font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(place.recommendedBy, id: \.self) { handle in
                        HStack(spacing: 6) {
                            Image(systemName: "person.crop.circle.fill")
                                .foregroundStyle(.primary)
                            Text(handle)
                                .font(.system(size: 13, weight: .medium))
                        }
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(Color(.secondarySystemBackground), in: Capsule())
                    }
                }
            }
        }
    }

    private var reelsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Reels & TikToks")
                    .font(.headline)
                Spacer()
                Text("\(place.reels.count)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(place.reels) { reel in
                        Button { selectedReel = reel } label: {
                            ReelTile(reel: reel)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            if let firstSummary = place.reels.first?.aiSummary {
                Text("AI summary: \(firstSummary)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground),
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }

    private var dishesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("What people are ordering")
                    .font(.headline)
                Spacer()
                Text("\(place.dishes.count) dishes")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            VStack(spacing: 0) {
                ForEach(place.dishes) { dish in
                    DishRow(dish: dish)
                    if dish.id != place.dishes.last?.id {
                        Divider().padding(.leading, 92)
                    }
                }
            }
        }
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Info")
                .font(.headline)
            InfoRow(icon: "clock", title: "Today", value: place.openingHoursToday)
            InfoRow(icon: "mappin.and.ellipse", title: "Address", value: place.address)
            InfoRow(icon: "flame", title: "Trend score", value: "\(place.trendScore) / 100")
        }
    }

    private var mapSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Where")
                .font(.headline)
            Map(initialPosition: .region(MKCoordinateRegion(
                center: place.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            )), interactionModes: []) {
                Marker(place.name, coordinate: place.coordinate)
                    .tint(.primary)
            }
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            Button {
                openInMaps()
            } label: {
                Label("Open in Apple Maps", systemImage: "arrow.up.right.square")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.black, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(.white)
            }
        }
    }

    private func openInMaps() {
        let item = MKMapItem(placemark: MKPlacemark(coordinate: place.coordinate))
        item.name = place.name
        item.openInMaps(launchOptions: [
            MKLaunchOptionsMapTypeKey: NSNumber(value: MKMapType.standard.rawValue)
        ])
    }
}

private struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .frame(width: 22)
                .foregroundStyle(.primary)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                Text(value)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }
}

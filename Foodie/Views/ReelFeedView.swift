import SwiftUI

/// A TikTok / Instagram-Reels-style vertical paging scroll that aggregates
/// every `Reel` imported from the places dataset into a single endless feed.
///
/// Each card is a full-screen page (snapping via `.scrollTargetBehavior(.paging)`)
/// rendering the reel thumbnail as a stand-in for the video, with the source
/// platform clearly badged. Tapping the card opens the existing
/// `ReelPlayerView`; tapping the linked place card opens the place detail.
struct ReelFeedView: View {
    /// When embedded in the home pager, closes reels and returns to the map.
    /// When `nil`, falls back to `dismiss()` (e.g. modal presentation).
    var onCloseToMap: (() -> Void)?

    @EnvironmentObject private var viewModel: PlacesViewModel
    @EnvironmentObject private var saved: SavedStore
    @EnvironmentObject private var auth: AuthStore

    @Environment(\.dismiss) private var dismiss

    @State private var activeItemID: String?
    @State private var presentedPlace: Place?
    @State private var presentedReel: Reel?
    @State private var showAuth = false

    init(onCloseToMap: (() -> Void)? = nil) {
        self.onCloseToMap = onCloseToMap
    }

    var body: some View {
        let items = viewModel.reelFeedItems

        ZStack {
            Color.black.ignoresSafeArea()

            if items.isEmpty {
                emptyState
            } else {
                feed(items: items)
            }

            topBar(items: items)
        }
        .preferredColorScheme(.dark)
        .sheet(item: $presentedPlace) { place in
            PlaceDetailView(place: place)
                .environmentObject(saved)
                .environmentObject(auth)
        }
        .sheet(item: $presentedReel) { reel in
            ReelPlayerView(reel: reel)
        }
        .sheet(isPresented: $showAuth) {
            AuthView()
                .environmentObject(auth)
        }
    }

    // MARK: - Feed

    @ViewBuilder
    private func feed(items: [ReelFeedItem]) -> some View {
        GeometryReader { geo in
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(items) { item in
                        ReelFeedCard(
                            item: item,
                            onOpenReel: { presentedReel = item.reel },
                            onOpenPlace: { presentedPlace = item.place },
                            onRequiresAuth: { showAuth = true }
                        )
                        .frame(width: geo.size.width, height: geo.size.height)
                        .id(item.id)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $activeItemID)
            .ignoresSafeArea()
            .onAppear { activeItemID = items.first?.id }
        }
    }

    // MARK: - Top bar

    private func topBar(items: [ReelFeedItem]) -> some View {
        VStack {
            HStack {
                Button { leaveFeed() } label: {
                    Image(systemName: onCloseToMap != nil ? "chevron.right" : "chevron.down")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(.ultraThinMaterial, in: Circle())
                }
                Spacer()
                Text("Reels")
                    .font(.system(size: 17, weight: .heavy))
                    .foregroundStyle(.white)
                Spacer()
                Text(positionLabel(items: items))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)
            Spacer()
        }
    }

    private func positionLabel(items: [ReelFeedItem]) -> String {
        guard !items.isEmpty,
              let active = activeItemID,
              let idx = items.firstIndex(where: { $0.id == active }) else {
            return "\(items.count) reels"
        }
        return "\(idx + 1) / \(items.count)"
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "play.rectangle.on.rectangle")
                .font(.system(size: 44))
                .foregroundStyle(.white.opacity(0.7))
            Text("No reels to show")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
            Text("Clear filters or zoom the map to import more videos.")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
            Button("Close") { leaveFeed() }
                .font(.system(size: 14, weight: .semibold))
                .padding(.horizontal, 18).padding(.vertical, 10)
                .background(Color.white, in: Capsule())
                .foregroundStyle(.black)
                .padding(.top, 6)
        }
        .padding(40)
    }

    private func leaveFeed() {
        if let onCloseToMap {
            onCloseToMap()
        } else {
            dismiss()
        }
    }
}

// MARK: - Card

private struct ReelFeedCard: View {
    let item: ReelFeedItem
    let onOpenReel: () -> Void
    let onOpenPlace: () -> Void
    let onRequiresAuth: () -> Void

    @State private var isPlaying = true

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImageWithPlaceholder(url: item.reel.thumbnailURL)
                .ignoresSafeArea()
                .overlay(Color.black.opacity(0.25))

            LinearGradient(
                colors: [.black.opacity(0.0), .black.opacity(0.55), .black.opacity(0.85)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            if !isPlaying {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 84))
                    .foregroundStyle(.white.opacity(0.95))
                    .shadow(radius: 10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            }

            VStack(alignment: .leading, spacing: 14) {
                sourceBadge
                Spacer(minLength: 0)
                placeCard
                creatorRow
                caption
                metrics
                openButton
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 28)
            .padding(.top, 60)

            sideActions
        }
        .contentShape(Rectangle())
        .onTapGesture { withAnimation { isPlaying.toggle() } }
    }

    private var sourceBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: item.reel.source.iconName)
                .font(.system(size: 12, weight: .heavy))
            Text(item.reel.source.label)
                .font(.system(size: 12, weight: .heavy))
                .tracking(0.4)
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var placeCard: some View {
        Button(action: onOpenPlace) {
            HStack(spacing: 10) {
                AsyncImageWithPlaceholder(url: item.place.heroImageURL)
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.place.name)
                        .font(.system(size: 15, weight: .bold))
                        .lineLimit(1)
                    HStack(spacing: 6) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 10))
                        Text(item.place.neighborhood)
                            .font(.system(size: 12))
                        Text("·")
                        Text(item.place.priceTier.symbol)
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(.white.opacity(0.9))
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(10)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }

    private var creatorRow: some View {
        HStack(spacing: 8) {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 24))
            VStack(alignment: .leading, spacing: 1) {
                Text(item.reel.authorDisplayName)
                    .font(.system(size: 14, weight: .bold))
                Text(item.reel.authorHandle)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.85))
            }
            Spacer()
        }
        .foregroundStyle(.white)
    }

    private var caption: some View {
        Text(item.reel.caption)
            .font(.system(size: 13))
            .foregroundStyle(.white)
            .lineLimit(3)
    }

    private var metrics: some View {
        HStack(spacing: 14) {
            Label(item.reel.formattedViews, systemImage: "play.fill")
            Label(item.reel.formattedLikes, systemImage: "heart.fill")
            Label(item.reel.postedAt.formatted(.relative(presentation: .named)),
                  systemImage: "clock")
        }
        .font(.system(size: 11, weight: .semibold))
        .foregroundStyle(.white.opacity(0.9))
    }

    private var openButton: some View {
        HStack(spacing: 10) {
            Button(action: onOpenReel) {
                HStack(spacing: 6) {
                    Image(systemName: "play.fill")
                    Text("Play")
                }
                .font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .foregroundStyle(.black)
            }
            .buttonStyle(.plain)

            Link(destination: item.reel.externalURL) {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.up.right.square")
                    Text("Open in \(item.reel.source.label)")
                        .lineLimit(1)
                }
                .font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .foregroundStyle(.white)
            }
        }
    }

    private var sideActions: some View {
        VStack(spacing: 18) {
            VStack(spacing: 4) {
                HeartButton(placeID: item.place.id,
                            style: .overlay,
                            onRequiresAuth: onRequiresAuth)
                Text("Save")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.white)
            }
            actionButton(icon: "ellipsis.message", label: "Notes")
            actionButton(icon: "square.and.arrow.up", label: "Share")
        }
        .padding(.trailing, 14)
        .padding(.bottom, 220)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
    }

    private func actionButton(icon: String, label: String) -> some View {
        Button { } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial, in: Circle())
                Text(label)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.white)
            }
        }
        .buttonStyle(.plain)
    }
}

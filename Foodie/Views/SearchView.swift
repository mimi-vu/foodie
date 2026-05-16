import SwiftUI

/// Full-screen search experience.
///
/// Three sections, in order:
///   1. "On Foodie"   — places in our own DB that match the query.
///   2. "From creators" — individual reels (TikTok / Instagram) whose caption,
///                        AI summary or author matches the query, pulled from
///                        our ingestion DB. Tappable to open the player.
///   3. "Search elsewhere" — cards that deep-link the query into TikTok,
///                           Instagram, YouTube Shorts and Google. Universal
///                           URLs, so they open the native app if installed.
struct SearchView: View {
    @EnvironmentObject private var viewModel: PlacesViewModel
    @EnvironmentObject private var saved: SavedStore
    @EnvironmentObject private var auth: AuthStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @State private var text: String = ""
    @State private var selectedReel: Reel?
    @State private var selectedPlace: Place?
    @FocusState private var isFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchField
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 12)

                Divider().opacity(0.4)

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 28) {
                        if text.trimmingCharacters(in: .whitespaces).isEmpty {
                            popularSearchesSection
                            browseByCuisineSection
                            featuredSection
                        } else {
                            let places = viewModel.searchResults(for: text)
                            let reels  = viewModel.matchingReels(for: text)

                            if !places.isEmpty {
                                placesSection(places)
                            }
                            if !reels.isEmpty {
                                reelsSection(reels)
                            }
                            externalSearchSection
                            if places.isEmpty && reels.isEmpty {
                                noLocalMatchesHint
                            }
                        }
                    }
                    .padding(.vertical, 22)
                    .padding(.bottom, 80)
                }
            }
            .background(Color(.systemBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .onAppear { isFocused = true }
            .sheet(item: $selectedReel) { ReelPlayerView(reel: $0) }
            .sheet(item: $selectedPlace) {
                PlaceDetailView(place: $0)
                    .environmentObject(saved)
                    .environmentObject(auth)
            }
        }
    }

    // MARK: Search field

    private var searchField: some View {
        HStack(spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search places, dishes, neighborhoods…", text: $text)
                    .focused($isFocused)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                if !text.isEmpty {
                    Button {
                        text = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(Color(.secondarySystemBackground), in: Capsule())

            Button("Cancel") { dismiss() }
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.primary)
        }
    }

    // MARK: Empty state

    private var popularSearchesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Popular searches")
            FlowLayout(spacing: 8) {
                ForEach(viewModel.suggestedQueries, id: \.self) { q in
                    Button { text = q } label: {
                        Text(q)
                            .font(.system(size: 13, weight: .medium))
                            .padding(.horizontal, 14).padding(.vertical, 9)
                            .background(Color(.secondarySystemBackground), in: Capsule())
                            .foregroundStyle(.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var browseByCuisineSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Browse by cuisine")
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 2),
                spacing: 10
            ) {
                ForEach(Cuisine.allCases) { cuisine in
                    Button { text = cuisine.label } label: {
                        HStack {
                            Text(cuisine.label)
                                .font(.system(size: 14, weight: .semibold))
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.secondary)
                        }
                        .padding(14)
                        .background(Color(.secondarySystemBackground),
                                    in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .foregroundStyle(.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Featured this week")
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 14) {
                    ForEach(viewModel.trending.prefix(6)) { place in
                        Button { selectedPlace = place } label: {
                            CarouselCard(place: place, width: 260, imageHeight: 160)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, 20)
            }
            .scrollTargetBehavior(.viewAligned)
        }
    }

    // MARK: Result sections

    private func placesSection(_ places: [Place]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("On Foodie · \(places.count)")
            VStack(spacing: 0) {
                ForEach(places) { place in
                    Button { selectedPlace = place } label: {
                        SearchResultRow(place: place)
                    }
                    .buttonStyle(.plain)
                    if place.id != places.last?.id {
                        Divider().padding(.leading, 88)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func reelsSection(_ items: [(place: Place, reel: Reel)]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("From creators · \(items.count)")
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 12) {
                    ForEach(items.prefix(20), id: \.reel.id) { item in
                        Button { selectedReel = item.reel } label: {
                            ReelSearchTile(place: item.place, reel: item.reel)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, 20)
            }
            .scrollTargetBehavior(.viewAligned)
        }
    }

    private var externalSearchSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Search elsewhere")
            VStack(spacing: 10) {
                ForEach(ExternalSearchProvider.allCases) { provider in
                    Button {
                        if let url = provider.searchURL(query: text) {
                            openURL(url)
                        }
                    } label: {
                        ExternalProviderRow(provider: provider, query: text)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var noLocalMatchesHint: some View {
        VStack(spacing: 6) {
            Text("No matches in Foodie yet")
                .font(.system(size: 15, weight: .semibold))
            Text("Try one of the platforms below — the next time someone in your city posts about “\(text)”, it'll show up here.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 28)
        .padding(.top, 12)
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 13, weight: .heavy))
            .tracking(0.8)
            .textCase(.uppercase)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 20)
    }
}

// MARK: - Row components

private struct SearchResultRow: View {
    let place: Place

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AsyncImageWithPlaceholder(url: place.heroImageURL)
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(place.name)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(1)
                    Spacer(minLength: 8)
                    HStack(spacing: 3) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                        Text(String(format: "%.1f", place.rating))
                            .font(.system(size: 13, weight: .medium))
                    }
                }
                Text("\(place.neighborhood)  ·  \(place.cuisines.map(\.label).joined(separator: ", "))  ·  \(place.priceTier.symbol)")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Image(systemName: "play.rectangle.fill")
                        .font(.system(size: 10))
                    Text("\(place.reels.count) reels · \(place.socialMentions) mentions")
                        .font(.system(size: 11, weight: .medium))
                }
                .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
    }
}

private struct ReelSearchTile: View {
    let place: Place
    let reel: Reel

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImageWithPlaceholder(url: reel.thumbnailURL)
                .frame(width: 150, height: 230)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            LinearGradient(
                colors: [.black.opacity(0.0), .black.opacity(0.75)],
                startPoint: .center, endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .frame(width: 150, height: 230)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 4) {
                    Image(systemName: reel.source.iconName)
                        .font(.system(size: 9))
                    Text(reel.source.label)
                        .font(.system(size: 10, weight: .semibold))
                }
                .padding(.horizontal, 6).padding(.vertical, 3)
                .background(.ultraThinMaterial, in: Capsule())
                .foregroundStyle(.white)

                Spacer()

                Text(place.name)
                    .font(.system(size: 12, weight: .bold))
                    .lineLimit(1)
                Text(reel.authorHandle)
                    .font(.system(size: 11))
                    .opacity(0.8)
                HStack(spacing: 8) {
                    Label(reel.formattedViews, systemImage: "play.fill")
                    Label(reel.formattedLikes, systemImage: "heart.fill")
                }
                .font(.system(size: 10, weight: .medium))
                .opacity(0.85)
            }
            .padding(10)
            .foregroundStyle(.white)
            .frame(width: 150, height: 230, alignment: .topLeading)

            Image(systemName: "play.circle.fill")
                .font(.system(size: 28))
                .foregroundStyle(.white.opacity(0.9))
                .frame(width: 150, height: 230)
        }
        .frame(width: 150, height: 230)
    }
}

private struct ExternalProviderRow: View {
    let provider: ExternalSearchProvider
    let query: String

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(provider.accent)
                Image(systemName: provider.systemIcon)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text("Search “\(query)” on \(provider.displayName)")
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(1)
                Text(provider.subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "arrow.up.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .foregroundStyle(.primary)
    }
}

// MARK: - Flow layout for popular-search pills

private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var size = layout(in: maxWidth, subviews: subviews)
        size.width = maxWidth.isFinite ? maxWidth : size.width
        return size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize,
                       subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            v.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing
            rowHeight = max(rowHeight, s.height)
        }
    }

    private func layout(in maxWidth: CGFloat, subviews: Subviews) -> CGSize {
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += s.width + spacing
            rowHeight = max(rowHeight, s.height)
        }
        return CGSize(width: maxWidth, height: y + rowHeight)
    }
}

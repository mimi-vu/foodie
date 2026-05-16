import SwiftUI

struct PlaceCard: View {
    let place: Place
    var imageHeight: CGFloat = 220
    var onRequiresAuth: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topLeading) {
                TabView {
                    ForEach([place.heroImageURL] + place.images, id: \.self) { url in
                        AsyncImageWithPlaceholder(url: url)
                            .clipped()
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .automatic))
                .frame(height: imageHeight)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                if let badge = place.trendBadge {
                    Text(badge.uppercased())
                        .font(.system(size: 10, weight: .heavy))
                        .tracking(1.0)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(12)
                }

                HStack {
                    Spacer()
                    HeartButton(placeID: place.id, style: .overlay, onRequiresAuth: onRequiresAuth)
                        .padding(10)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(place.name)
                        .font(.system(size: 16, weight: .semibold))
                        .lineLimit(1)
                    Spacer()
                    HStack(spacing: 3) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 11))
                        Text(String(format: "%.1f", place.rating))
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundStyle(.primary)
                }

                Text("\(place.neighborhood)  ·  \(place.cuisines.map(\.label).joined(separator: ", "))")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Image(systemName: "play.rectangle.fill")
                            .font(.system(size: 11))
                        Text("\(place.reels.count) reels")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(.secondary)

                    Text("·")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)

                    Text("\(place.socialMentions) mentions")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text(place.priceTier.symbol)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.primary)
                }
            }
            .padding(.horizontal, 2)
        }
    }
}

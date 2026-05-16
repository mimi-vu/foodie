import SwiftUI

/// Compact restaurant card used inside `PlaceCarousel`.
/// Uber-Eats-shaped: tall hero image, terse metadata row, single line.
struct CarouselCard: View {
    let place: Place
    var width: CGFloat = 280
    var imageHeight: CGFloat = 180
    var onRequiresAuth: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topLeading) {
                AsyncImageWithPlaceholder(url: place.heroImageURL)
                    .frame(width: width, height: imageHeight)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                if let badge = place.trendBadge {
                    Text(badge.uppercased())
                        .font(.system(size: 10, weight: .heavy))
                        .tracking(1.0)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(.ultraThinMaterial, in: Capsule())
                        .foregroundStyle(.primary)
                        .padding(10)
                }

                HStack {
                    Spacer()
                    HeartButton(placeID: place.id, style: .overlay, onRequiresAuth: onRequiresAuth)
                        .padding(8)
                }
                .frame(width: width)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(place.name)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(1)
                    Spacer(minLength: 6)
                    HStack(spacing: 3) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                        Text(String(format: "%.1f", place.rating))
                            .font(.system(size: 13, weight: .medium))
                    }
                }
                .foregroundStyle(.primary)

                Text("\(place.neighborhood)  ·  \(place.cuisines.map(\.label).joined(separator: ", "))")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Image(systemName: "play.rectangle.fill")
                            .font(.system(size: 10))
                        Text("\(place.reels.count) reels")
                    }
                    Text("·")
                    Text("\(place.socialMentions) mentions")
                    Spacer()
                    Text(place.priceTier.symbol)
                        .foregroundStyle(.primary)
                }
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 2)
        }
        .frame(width: width)
    }
}

import SwiftUI

/// Horizontal snapping carousel of places, Uber-Eats / Apple-Maps style.
/// Swipe left/right to page through restaurants. Uses iOS 17's
/// `scrollTargetBehavior(.viewAligned)` for native snap feel.
struct PlaceCarousel: View {
    let title: String
    var subtitle: String? = nil
    let places: [Place]
    let onSelect: (Place) -> Void
    var onSeeAll: (() -> Void)? = nil
    var onRequiresAuth: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 14) {
                    ForEach(places) { place in
                        Button {
                            onSelect(place)
                        } label: {
                            CarouselCard(place: place, onRequiresAuth: onRequiresAuth)
                                .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, 20)
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollClipDisabled()
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(.primary)
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if let onSeeAll {
                Button("See all", action: onSeeAll)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.primary)
            }
        }
        .padding(.horizontal, 20)
    }
}

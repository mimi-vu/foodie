import SwiftUI

struct ReelTile: View {
    let reel: Reel

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImageWithPlaceholder(url: reel.thumbnailURL)
                .frame(width: 170, height: 280)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            LinearGradient(
                colors: [.black.opacity(0.0), .black.opacity(0.65)],
                startPoint: .center,
                endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .frame(width: 170, height: 280)

            HStack {
                Image(systemName: reel.source.iconName)
                Text(reel.source.label)
                    .font(.system(size: 11, weight: .semibold))
            }
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(.ultraThinMaterial, in: Capsule())
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .topLeading)

            VStack(alignment: .leading, spacing: 4) {
                Text(reel.authorHandle)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                HStack(spacing: 8) {
                    Label(reel.formattedViews, systemImage: "play.fill")
                    Label(reel.formattedLikes, systemImage: "heart.fill")
                }
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.95))
            }
            .padding(12)

            Image(systemName: "play.circle.fill")
                .font(.system(size: 36))
                .foregroundStyle(.white.opacity(0.95))
                .shadow(color: .black.opacity(0.4), radius: 4)
                .frame(width: 170, height: 280)
        }
        .frame(width: 170, height: 280)
    }
}

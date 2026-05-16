import SwiftUI

/// Full-screen "player" for a Reel/TikTok.
///
/// In production this should host either:
///   - the official TikTok oEmbed iframe, served via a `WKWebView`
///     (`https://www.tiktok.com/oembed?url=…` returns the embed HTML), or
///   - the official Instagram oEmbed for Reels.
///
/// The current implementation displays the thumbnail with a simulated playback
/// affordance plus all the metadata the AI pipeline extracted, so it's visually
/// faithful and ready to be swapped for a `WKWebView` once you have real URLs.
struct ReelPlayerView: View {
    let reel: Reel
    @Environment(\.dismiss) private var dismiss
    @State private var isPlaying = true

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            AsyncImageWithPlaceholder(url: reel.thumbnailURL)
                .ignoresSafeArea()
                .overlay(Color.black.opacity(0.25))

            VStack {
                topBar
                Spacer()
                bottomOverlay
            }

            if !isPlaying {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.white.opacity(0.95))
                    .shadow(radius: 8)
                    .onTapGesture { withAnimation { isPlaying = true } }
            }
        }
        .onTapGesture { withAnimation { isPlaying.toggle() } }
        .preferredColorScheme(.dark)
    }

    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .padding(10)
                    .background(.ultraThinMaterial, in: Circle())
            }
            Spacer()
            Label(reel.source.label, systemImage: reel.source.iconName)
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
        }
        .padding()
        .foregroundStyle(.white)
    }

    private var bottomOverlay: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(.white)
                VStack(alignment: .leading) {
                    Text(reel.authorDisplayName)
                        .font(.system(size: 15, weight: .bold))
                    Text(reel.authorHandle)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                Button {} label: {
                    Text("Follow")
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(Color.white, in: Capsule())
                        .foregroundStyle(.black)
                }
            }

            Text(reel.caption)
                .font(.system(size: 14))
                .lineLimit(3)

            HStack(spacing: 16) {
                Label(reel.formattedViews, systemImage: "play.fill")
                Label(reel.formattedLikes, systemImage: "heart.fill")
                Label(reel.postedAt.formatted(.relative(presentation: .named)),
                      systemImage: "clock")
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(.white.opacity(0.85))

            Text(reel.aiSummary)
                .font(.system(size: 13).italic())
                .foregroundStyle(.white)
                .padding(10)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))

            HStack(spacing: 10) {
                Link(destination: reel.externalURL) {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.up.right.square")
                        Text("Open in \(reel.source.label)")
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(.white, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(.black)
                }
            }
        }
        .padding()
        .padding(.bottom, 12)
        .foregroundStyle(.white)
        .background(
            LinearGradient(
                colors: [.clear, .black.opacity(0.55), .black.opacity(0.85)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }
}

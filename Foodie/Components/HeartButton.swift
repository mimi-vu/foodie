import SwiftUI

/// Reactive heart that respects the shared `SavedStore`.
/// Two visual styles:
/// - `.overlay` — for use on top of imagery (white outline / red fill, with shadow).
/// - `.plain` — for use inside detail views (system colors).
///
/// If the user isn't signed in, tapping the heart fires `onRequiresAuth`
/// so the surrounding view can present the auth sheet.
struct HeartButton: View {
    enum Style { case overlay, plain }

    let placeID: String
    var style: Style = .overlay
    var onRequiresAuth: () -> Void = {}

    @EnvironmentObject private var saved: SavedStore
    @State private var animatePulse = false

    var body: some View {
        let isSaved = saved.isSaved(placeID)
        Button {
            tap(isSaved: isSaved)
        } label: {
            ZStack {
                if style == .overlay {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 36, height: 36)
                }
                Image(systemName: isSaved ? "heart.fill" : "heart")
                    .font(.system(size: style == .overlay ? 16 : 18, weight: .semibold))
                    .foregroundStyle(heartColor(isSaved: isSaved))
                    .shadow(color: style == .overlay ? .black.opacity(0.18) : .clear, radius: 2)
                    .scaleEffect(animatePulse ? 1.18 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isSaved ? "Unsave" : "Save")
    }

    private func heartColor(isSaved: Bool) -> Color {
        if isSaved {
            return .red
        }
        return style == .overlay ? .white : .primary
    }

    private func tap(isSaved: Bool) {
        // Visual pulse irrespective of result.
        withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
            animatePulse = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                animatePulse = false
            }
        }
        Task {
            do {
                try await saved.toggle(placeId: placeID)
            } catch SavedError.notAuthenticated {
                onRequiresAuth()
            } catch {
                // Silent — store already reverted optimistic state.
            }
        }
    }
}

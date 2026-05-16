import SwiftUI

/// Airbnb-style draggable bottom sheet with three detents (peek, half, full).
/// Wraps SwiftUI's native `.presentationDetents` mechanism but applied to an
/// always-visible content view rather than a modal.
struct BottomSheet<Content: View>: View {
    enum Detent: CGFloat, CaseIterable {
        case peek = 0.18
        case half = 0.5
        case full = 0.92
    }

    @Binding var detent: Detent
    @ViewBuilder let content: () -> Content

    @GestureState private var dragOffset: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let height = geo.size.height
            let targetHeight = height * detent.rawValue
            let currentHeight = max(60, targetHeight - dragOffset)

            VStack(spacing: 0) {
                Capsule()
                    .fill(Color.secondary.opacity(0.4))
                    .frame(width: 40, height: 5)
                    .padding(.top, 8)
                    .padding(.bottom, 6)

                content()
            }
            .frame(maxWidth: .infinity)
            .frame(height: currentHeight, alignment: .top)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.background)
                    .shadow(color: .black.opacity(0.15), radius: 16, y: -4)
            )
            .frame(maxHeight: .infinity, alignment: .bottom)
            .gesture(
                DragGesture()
                    .updating($dragOffset) { value, state, _ in
                        state = value.translation.height
                    }
                    .onEnded { value in
                        let predicted = currentHeight - value.predictedEndTranslation.height
                        let ratio = predicted / height
                        let next = Detent.allCases.min(by: {
                            abs($0.rawValue - ratio) < abs($1.rawValue - ratio)
                        }) ?? .half
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                            detent = next
                        }
                    }
            )
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: detent)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

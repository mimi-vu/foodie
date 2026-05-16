import SwiftUI

/// Clean monochrome price-pin in the Apple Maps / Resy spirit.
/// Unselected: small white pill with the price tier.
/// Selected:   black pill with the place name + price tier.
struct PricePinView: View {
    let place: Place
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 0) {
            label
                .padding(.horizontal, isSelected ? 12 : 10)
                .padding(.vertical, isSelected ? 8 : 6)
                .background(
                    Capsule(style: .continuous)
                        .fill(isSelected ? Color.black : Color.white)
                )
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(Color.black.opacity(isSelected ? 0 : 0.12), lineWidth: 1)
                )
                .foregroundStyle(isSelected ? .white : .black)
                .shadow(color: .black.opacity(0.22), radius: isSelected ? 10 : 4, x: 0, y: 2)
                .scaleEffect(isSelected ? 1.05 : 1.0)
                .animation(.spring(response: 0.35, dampingFraction: 0.78), value: isSelected)

            Triangle()
                .fill(isSelected ? Color.black : Color.white)
                .frame(width: 8, height: 5)
                .offset(y: -1)
                .shadow(color: .black.opacity(0.06), radius: 1, y: 1)
        }
    }

    @ViewBuilder
    private var label: some View {
        if isSelected {
            HStack(spacing: 8) {
                Text(place.name)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                Text(place.priceTier.symbol)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .opacity(0.75)
            }
        } else {
            Text(place.priceTier.symbol)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .tracking(0.5)
        }
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

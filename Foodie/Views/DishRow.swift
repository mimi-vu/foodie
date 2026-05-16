import SwiftUI

struct DishRow: View {
    let dish: Dish

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AsyncImageWithPlaceholder(url: dish.imageURL)
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(dish.name)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(1)
                    Spacer(minLength: 8)
                    Text(dish.formattedPrice)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.primary)
                }

                Text(dish.description)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                HStack(spacing: 6) {
                    StrengthBars(level: dish.recommendationStrength)
                    Text(dish.strengthLabel.uppercased())
                        .font(.system(size: 10, weight: .heavy))
                        .tracking(0.8)
                        .foregroundStyle(.primary)
                    if let quote = dish.praiseQuote {
                        Text("· \"\(quote)\"")
                            .font(.system(size: 12).italic())
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .padding(.top, 2)
            }
        }
        .padding(.vertical, 6)
    }
}

private struct StrengthBars: View {
    let level: Int
    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { i in
                Capsule()
                    .fill(i <= level ? Color.primary : Color.secondary.opacity(0.25))
                    .frame(width: 4, height: 10)
            }
        }
    }
}

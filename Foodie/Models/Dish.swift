import Foundation

struct Dish: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let description: String
    let priceCents: Int?
    let currency: String
    let imageURL: URL?
    /// Direct quote pulled from the reel that praises this dish.
    let praiseQuote: String?
    /// 1–5 — how often this dish is recommended across reels for this place.
    let recommendationStrength: Int

    var formattedPrice: String {
        guard let cents = priceCents else { return "—" }
        let dollars = Double(cents) / 100
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = currency
        f.maximumFractionDigits = dollars.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2
        return f.string(from: NSNumber(value: dollars)) ?? "$\(dollars)"
    }

    var strengthLabel: String {
        switch recommendationStrength {
        case 5: return "Must order"
        case 4: return "Crowd favourite"
        case 3: return "Popular"
        case 2: return "Mentioned"
        default: return "Spotted"
        }
    }
}

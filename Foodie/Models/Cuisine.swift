import SwiftUI

enum Cuisine: String, CaseIterable, Codable, Identifiable, Hashable {
    case italian, japanese, korean, vietnamese, thai, chinese
    case mexican, american, french, spanish, middleEastern = "middle_eastern"
    case indian, mediterranean, brunch, cafe, dessert, bakery, vegan, seafood, bbq, fusion

    var id: String { rawValue }

    var label: String {
        switch self {
        case .middleEastern: return "Middle Eastern"
        case .bbq: return "BBQ"
        case .cafe: return "Cafe"
        default: return rawValue.prefix(1).uppercased() + rawValue.dropFirst()
        }
    }
}

enum PriceTier: Int, CaseIterable, Codable, Identifiable, Hashable {
    case cheap = 1
    case moderate = 2
    case spendy = 3
    case fancy = 4

    var id: Int { rawValue }
    var symbol: String { String(repeating: "$", count: rawValue) }
    var label: String {
        switch self {
        case .cheap: return "Under $20"
        case .moderate: return "$20–40"
        case .spendy: return "$40–80"
        case .fancy: return "$80+"
        }
    }
}

import Foundation

struct CryptoTicker: Identifiable, Sendable {
    let id: String
    var price: String
    var open24h: String
    var high24h: String
    var low24h: String
    var volume24h: String

    var priceDouble: Double {
        Double(price) ?? 0
    }

    var priceChangePercent: Double {
        guard let open = Double(open24h), open > 0, let current = Double(price) else {
            return 0
        }
        return ((current - open) / open) * 100
    }

    var isPositive: Bool {
        priceChangePercent >= 0
    }
}

nonisolated struct TickerMessage: Decodable, Sendable {
    let type: String
    let productId: String
    let price: String
    let open24h: String
    let high24h: String
    let low24h: String
    let volume24h: String

    enum CodingKeys: String, CodingKey {
        case type
        case productId = "product_id"
        case price
        case open24h = "open_24h"
        case high24h = "high_24h"
        case low24h = "low_24h"
        case volume24h = "volume_24h"
    }
}

nonisolated struct SubscribeMessage: Encodable, Sendable {
    let type = "subscribe"
    let productIds: [String]
    let channels: [String]

    enum CodingKeys: String, CodingKey {
        case type
        case productIds = "product_ids"
        case channels
    }
}

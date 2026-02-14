import Foundation
import Observation

@Observable
final class CoinbaseWebSocketService: @unchecked Sendable {
    private(set) var tickers: [String: CryptoTicker] = [:]
    private(set) var isConnected = false

    private var webSocketTask: URLSessionWebSocketTask?
    private let session = URLSession(configuration: .default)
    private let url = URL(string: "wss://ws-feed.exchange.coinbase.com")!

    let productIds = [
        "BTC-USD",
        "ETH-USD",
        "SOL-USD",
        "DOGE-USD",
        "ADA-USD",
        "XRP-USD",
        "DOT-USD",
        "AVAX-USD",
        "LINK-USD",
        "MATIC-USD"
    ]

    var sortedTickers: [CryptoTicker] {
        productIds.compactMap { tickers[$0] }
    }

    func connect() {
        guard webSocketTask == nil else { return }

        let task = session.webSocketTask(with: url)
        webSocketTask = task
        task.resume()
        isConnected = true
        subscribe()
        receiveMessages()
    }

    func disconnect() {
        webSocketTask?.cancel(with: .normalClosure, reason: nil)
        webSocketTask = nil
        isConnected = false
    }

    private func subscribe() {
        let message = SubscribeMessage(
            productIds: productIds,
            channels: ["ticker"]
        )
        guard let data = try? JSONEncoder().encode(message),
              let string = String(data: data, encoding: .utf8) else { return }

        webSocketTask?.send(.string(string)) { [weak self] error in
            if error != nil {
                self?.handleDisconnect()
            }
        }
    }

    private func receiveMessages() {
        webSocketTask?.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    self.handleMessage(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        self.handleMessage(text)
                    }
                @unknown default:
                    break
                }
                self.receiveMessages()
            case .failure:
                self.handleDisconnect()
            }
        }
    }

    nonisolated private func handleMessage(_ text: String) {
        guard let data = text.data(using: .utf8) else { return }
        guard let ticker = try? JSONDecoder().decode(TickerMessage.self, from: data),
              ticker.type == "ticker" else { return }

        let crypto = CryptoTicker(
            id: ticker.productId,
            price: ticker.price,
            open24h: ticker.open24h,
            high24h: ticker.high24h,
            low24h: ticker.low24h,
            volume24h: ticker.volume24h
        )

        DispatchQueue.main.async { [weak self] in
            self?.tickers[ticker.productId] = crypto
        }
    }

    private func handleDisconnect() {
        DispatchQueue.main.async { [weak self] in
            self?.isConnected = false
            self?.webSocketTask = nil
        }
        // Reconnect after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.connect()
        }
    }
}

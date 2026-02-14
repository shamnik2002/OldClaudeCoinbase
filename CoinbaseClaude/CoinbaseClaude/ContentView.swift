import SwiftUI

struct ContentView: View {
    @State private var service = CoinbaseWebSocketService()

    var body: some View {
        NavigationStack {
            Group {
                if service.sortedTickers.isEmpty {
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Connecting to Coinbase...")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    List(service.sortedTickers) { ticker in
                        CryptoRowView(ticker: ticker)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Crypto Prices")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    ConnectionStatusView(isConnected: service.isConnected)
                }
            }
        }
        .onAppear {
            service.connect()
        }
        .onDisappear {
            service.disconnect()
        }
    }
}

struct CryptoRowView: View {
    let ticker: CryptoTicker

    private var cryptoName: String {
        let symbol = ticker.id.replacingOccurrences(of: "-USD", with: "")
        let names: [String: String] = [
            "BTC": "Bitcoin",
            "ETH": "Ethereum",
            "SOL": "Solana",
            "DOGE": "Dogecoin",
            "ADA": "Cardano",
            "XRP": "XRP",
            "DOT": "Polkadot",
            "AVAX": "Avalanche",
            "LINK": "Chainlink",
            "MATIC": "Polygon"
        ]
        return names[symbol] ?? symbol
    }

    private var symbol: String {
        ticker.id.replacingOccurrences(of: "-USD", with: "")
    }

    private var formattedPrice: String {
        let value = ticker.priceDouble
        if value >= 1 {
            return String(format: "$%.2f", value)
        } else {
            return String(format: "$%.6f", value)
        }
    }

    private var changeText: String {
        String(format: "%+.2f%%", ticker.priceChangePercent)
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(symbol)
                    .font(.headline)
                    .fontWeight(.bold)
                Text(cryptoName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(formattedPrice)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .monospacedDigit()
                Text(changeText)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(ticker.isPositive ? .green : .red)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ConnectionStatusView: View {
    let isConnected: Bool

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(isConnected ? .green : .red)
                .frame(width: 8, height: 8)
            Text(isConnected ? "Live" : "Offline")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    ContentView()
}

//
//  RateService.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import Foundation

class RateService {
    static let shared = RateService()
    
    private let baseURL = "https://api.coingecko.com/api/v3"
    
    // Convert crypto symbols to CoinGecko IDs
    private func cryptoSymbolToId(_ symbol: String) -> String {
        switch symbol.uppercased() {
        case "ETH": return "ethereum"
        case "USDT": return "tether"
        default: return symbol.lowercased()
        }
    }

    func getExchangeRate(from fiat: String = "usd", to crypto: String) async throws -> Double {
        let cryptoId = cryptoSymbolToId(crypto)
        let urlString = "\(baseURL)/simple/price?ids=\(cryptoId)&vs_currencies=\(fiat)"

        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode([String: [String: Double]].self, from: data)

        guard let cryptoData = response[cryptoId],
              let rate = cryptoData[fiat] else {
            throw NSError(domain: "RateService", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid response format or crypto symbol: \(crypto)"])
        }

        return rate
    }
    
    // Fallback rates for demo/offline mode
    private func getFallbackRate(for crypto: String) -> Double {
        switch crypto.uppercased() {
        case "ETH": return 1850.0  // Current approx ETH/USD rate
        case "USDT": return 1.0    // USDT is pegged to USD
        default: return 1.0
        }
    }

    func createQuote(fiatAmount: Double, cryptoSymbol: String) async throws -> Quote {
        do {
            let rate = try await getExchangeRate(to: cryptoSymbol)
            let cryptoAmount = fiatAmount / rate

            return Quote(
                fiatAmount: fiatAmount,
                cryptoSymbol: cryptoSymbol,
                cryptoAmount: cryptoAmount,
                exchangeRate: rate,
                isFallback: false
            )
        } catch {
            // In demo mode or when network fails, use fallback rates
            let fallbackRate = getFallbackRate(for: cryptoSymbol)
            let cryptoAmount = fiatAmount / fallbackRate

            return Quote(
                fiatAmount: fiatAmount,
                cryptoSymbol: cryptoSymbol,
                cryptoAmount: cryptoAmount,
                exchangeRate: fallbackRate,
                isFallback: true
            )
        }
    }
}


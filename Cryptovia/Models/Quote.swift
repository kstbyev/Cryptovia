//
//  Quote.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import Foundation

struct Quote {
    let fiatAmount: Double
    let cryptoSymbol: String // e.g., "ETH", "USDT"
    let cryptoAmount: Double
    let exchangeRate: Double // fiat per crypto
    let lastUpdated: Date
    let isFallback: Bool // true if using fallback rate (network unavailable)
    
    init(fiatAmount: Double, cryptoSymbol: String, cryptoAmount: Double, exchangeRate: Double, lastUpdated: Date = Date(), isFallback: Bool = false) {
        self.fiatAmount = fiatAmount
        self.cryptoSymbol = cryptoSymbol
        self.cryptoAmount = cryptoAmount
        self.exchangeRate = exchangeRate
        self.lastUpdated = lastUpdated
        self.isFallback = isFallback
    }
}

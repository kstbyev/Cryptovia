//
//  GasOption.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import Foundation

enum GasSpeed: String, Codable {
    case slow
    case medium
    case fast
}

struct GasOption: Identifiable {
    let id = UUID()
    let speed: GasSpeed
    let gasPrice: Double // in gwei
    let estimatedTime: String // e.g., "<30s", "3-5min"
    let costUSD: Double // estimated cost in USD
    
    var displayName: String {
        switch speed {
        case .slow: return "Slow"
        case .medium: return "Medium"
        case .fast: return "Fast"
        }
    }
}

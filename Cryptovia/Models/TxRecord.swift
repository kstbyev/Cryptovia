//
//  TxRecord.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import Foundation

enum TxStatus: String, Codable {
    case pending
    case success
    case failed
}

struct TxRecord: Identifiable, Codable {
    let id: UUID
    let amount: Double // crypto amount
    let token: String // crypto symbol
    let address: String // recipient address
    let status: TxStatus
    let timestamp: Date
    let txHash: String?
    let isDemo: Bool // true for demo mode transactions
    
    init(id: UUID = UUID(), amount: Double, token: String, address: String, status: TxStatus = .pending, timestamp: Date = Date(), txHash: String? = nil, isDemo: Bool = false) {
        self.id = id
        self.amount = amount
        self.token = token
        self.address = address
        self.status = status
        self.timestamp = timestamp
        self.txHash = txHash
        self.isDemo = isDemo
    }
}

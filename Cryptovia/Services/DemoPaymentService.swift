//
//  DemoPaymentService.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import Foundation

class DemoPaymentService {
    static let shared = DemoPaymentService()
    
    func simulatePayment(cryptoAmount: Double, token: String, address: String) async throws -> String {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        
        // Generate fake txHash
        let fakeTxHash = "0x" + UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased().prefix(64)
        
        // Create demo transaction record
        let record = TxRecord(
            amount: cryptoAmount,
            token: token,
            address: address,
            status: .pending,
            txHash: String(fakeTxHash),
            isDemo: true
        )
        
        HistoryStore.shared.saveTransaction(record)
        
        // Simulate status change after delay
        Task {
            try? await Task.sleep(nanoseconds: 10_000_000_000) // 10 seconds
            HistoryStore.shared.updateTransactionStatus(txHash: String(fakeTxHash), status: .success)
        }
        
        return String(fakeTxHash)
    }
    
    func simulateGasOptions() -> [GasOption] {
        return [
            GasOption(speed: .slow, gasPrice: 10.0, estimatedTime: "5-10 min", costUSD: 0.5),
            GasOption(speed: .medium, gasPrice: 20.0, estimatedTime: "1-3 min", costUSD: 1.0),
            GasOption(speed: .fast, gasPrice: 50.0, estimatedTime: "<30 sec", costUSD: 2.5)
        ]
    }
}

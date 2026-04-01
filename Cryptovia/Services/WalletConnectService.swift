//
//  WalletConnectService.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import Foundation

class WalletConnectService {
    static let shared = WalletConnectService()

    private(set) var isConnected = false
    private(set) var walletAddress: String?

    func connectWallet() async throws {
        try await Task.sleep(nanoseconds: 3_000_000_000)
        walletAddress = "0x742d35Cc6634C0532925a3b844Bc454e4438f44e"
        isConnected = true
    }

    func sendTransaction(to address: String, amount: Double, token: String, gasPrice: Double) async throws -> String {
        guard isConnected, let _ = walletAddress else {
            throw NSError(domain: "WalletConnectService", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "Wallet not connected"])
        }

        try await Task.sleep(nanoseconds: 2_000_000_000)

        if SecurityService.shared.isDemoModeEnabled() {
            // ✅ правильное название метода
            return await DemoPaymentService.shared.simulateTransaction(
                amount: amount,
                token: token,
                to: address
            )
        }

        // Реальный режим — mock txHash
        let txHash = "0x" + UUID().uuidString
            .replacingOccurrences(of: "-", with: "")
            .lowercased()
            .prefix(64)

        let record = TxRecord(
            amount: amount,
            token: token,
            address: address,
            status: .pending,
            txHash: String(txHash),
            isDemo: false
        )
        HistoryStore.shared.saveTransaction(record)

        return String(txHash)
    }

    func disconnect() {
        isConnected = false
        walletAddress = nil
    }
}

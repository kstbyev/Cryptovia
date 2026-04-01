//
//  DemoPaymentService.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import Foundation

class DemoPaymentService {
    static let shared = DemoPaymentService()

    private var confirmationCounters: [String: Int] = [:]

    // MARK: - Gas Options

    func simulateGasOptions() -> [GasOption] {
        [
            GasOption(speed: .slow,   gasPrice: 12.0, estimatedTime: "5-10 min", costUSD: 0.60),
            GasOption(speed: .medium, gasPrice: 25.0, estimatedTime: "1-3 min",  costUSD: 1.25),
            GasOption(speed: .fast,   gasPrice: 65.0, estimatedTime: "<30 sec",  costUSD: 3.20)
        ]
    }

    // MARK: - Wallet Connection

    func simulateWalletConnection() async -> String {
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        return generateDemoAddress()
    }

    // MARK: - Transaction

    func simulateTransaction(amount: Double, token: String, to address: String) async -> String {
        try? await Task.sleep(nanoseconds: 1_500_000_000)

        let hash = generateDemoTxHash()

        let record = TxRecord(
            amount: amount,
            token: token,
            address: address,
            status: .pending,
            txHash: hash,
            isDemo: true
        )

        // ✅ saveTransaction — правильный метод из твоего HistoryStore
        await MainActor.run {
            HistoryStore.shared.saveTransaction(record)
        }

        // ✅ Без txSent и без isDemo — под твой SecurityEventLogger
        SecurityEventLogger.shared.log(.txConfirmed, details: "Demo tx sent: \(hash.prefix(10))...")

        return hash
    }

    // MARK: - Confirmations

    func simulateConfirmations(txHash: String) async -> (status: TxStatus, confirmations: Int) {
        try? await Task.sleep(nanoseconds: 500_000_000)

        let current = confirmationCounters[txHash, default: 0]
        let next = min(current + Int.random(in: 2...4), 12)
        confirmationCounters[txHash] = next

        let status: TxStatus = next >= 3 ? .success : .pending
        return (status, next)
    }

    // MARK: - QR URI

    func generateDemoWCUri() -> String {
        let key = UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
        return "wc:\(key)@2?relay-protocol=irn&symKey=\(key)"
    }

    // MARK: - Generators

    func generateDemoAddress() -> String {
        "0x" + String((0..<40).map { _ in "0123456789abcdef".randomElement()! })
    }

    func generateDemoTxHash() -> String {
        "0x" + String((0..<64).map { _ in "0123456789abcdef".randomElement()! })
    }
}

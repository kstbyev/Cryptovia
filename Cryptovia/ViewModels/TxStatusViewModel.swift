//
//  TxStatusViewModel.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI
import Combine

@MainActor
class TxStatusViewModel: ObservableObject {
    @Published var status: TxStatus = .pending
    @Published var confirmations = 0
    @Published var maxConfirmations = 12
    @Published var isLoading = true
    @Published var errorMessage: String?
    @Published var canGoToHistory = false
    
    let txHash: String
    private var monitoringTask: Task<Void, Never>?
    private let isDemo: Bool
    
    init(txHash: String) {
        self.txHash = txHash
        self.isDemo = SecurityService.shared.isDemoModeEnabled()
        startMonitoring()
    }
    
    deinit {
        monitoringTask?.cancel()
    }
    
    // MARK: - Monitoring
    
    func startMonitoring() {
        monitoringTask?.cancel()
        monitoringTask = Task { [weak self] in
            guard let self else { return }
            
            await self.checkStatus()
            
            while !Task.isCancelled {
                let isDone = self.status != .pending || self.confirmations >= self.maxConfirmations
                if isDone { break }
                
                let delay: UInt64 = self.isDemo ? 3_000_000_000 : 10_000_000_000
                try? await Task.sleep(nanoseconds: delay)
                
                if Task.isCancelled { break }
                await self.checkStatus()
            }
        }
    }
    
    func checkStatus() async {
        do {
            let newStatus: TxStatus
            let newConfirmations: Int
            
            if isDemo {
                (newStatus, newConfirmations) = await DemoPaymentService.shared.simulateConfirmations(txHash: txHash)
            } else {
                newStatus = try await RpcStatusService.shared.getTransactionStatus(txHash: txHash)
                newConfirmations = try await RpcStatusService.shared.getConfirmations(txHash: txHash)
            }
            
            self.status = newStatus
            self.confirmations = min(newConfirmations, maxConfirmations)
            self.isLoading = false
            self.errorMessage = nil
            
            if newStatus != .pending || newConfirmations >= maxConfirmations {
                self.canGoToHistory = true
                monitoringTask?.cancel()
                HistoryStore.shared.updateTransactionStatus(txHash: txHash, status: newStatus)
                
                let eventType: SecurityEvent.EventType = newStatus == .success ? .txConfirmed : .txFailed
                SecurityEventLogger.shared.log(eventType, details: "Hash: \(txHash.prefix(10))...")
            }
        } catch {
            self.isLoading = false
            if !isDemo {
                self.errorMessage = "Checking status... (configure RPC endpoint for real-time updates)"
            }
        }
    }
    
    func forceComplete() {
        monitoringTask?.cancel()
        status = .success
        confirmations = maxConfirmations
        canGoToHistory = true
        errorMessage = nil
        HistoryStore.shared.updateTransactionStatus(txHash: txHash, status: .success)
        SecurityEventLogger.shared.log(.txConfirmed, details: "Manually completed")
    }
}

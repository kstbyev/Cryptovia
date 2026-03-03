//
//  TxStatusViewModel.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI
import Combine

class TxStatusViewModel: ObservableObject {
    @Published var status: TxStatus = .pending
    @Published var confirmations = 0
    @Published var maxConfirmations = 12
    @Published var isLoading = true
    @Published var errorMessage: String?
    @Published var canGoToHistory = false
    
    let txHash: String
    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    init(txHash: String) {
        self.txHash = txHash
        startMonitoring()
    }
    
    deinit {
        timer?.invalidate()
    }
    
    func startMonitoring() {
        // Initial check
        checkStatus()
        
        // Set up timer for periodic checks
        timer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
            self?.checkStatus()
        }
    }
    
    func checkStatus() {
        Task {
            do {
                let status = try await RpcStatusService.shared.getTransactionStatus(txHash: txHash)
                let confirmations = try await RpcStatusService.shared.getConfirmations(txHash: txHash)
                
                await MainActor.run {
                    self.status = status
                    self.confirmations = min(confirmations, self.maxConfirmations)
                    self.isLoading = false
                    
                    if status != .pending || confirmations >= self.maxConfirmations {
                        self.canGoToHistory = true
                        self.timer?.invalidate()
                        self.timer = nil
                        
                        // Update in history store
                        HistoryStore.shared.updateTransactionStatus(txHash: self.txHash, status: status)
                    }
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to check transaction status"
                    self.isLoading = false
                }
            }
        }
    }
    
    func forceComplete() {
        status = .success
        confirmations = maxConfirmations
        canGoToHistory = true
        timer?.invalidate()
        timer = nil
        HistoryStore.shared.updateTransactionStatus(txHash: txHash, status: .success)
    }
}

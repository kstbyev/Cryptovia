//
//  WalletConnectViewModel.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI
import Combine

class WalletConnectViewModel: ObservableObject {
    @Published var isConnecting = false
    @Published var isConnected = false
    @Published var walletAddress: String?
    @Published var isSendingTransaction = false
    @Published var transactionHash: String?
    @Published var errorMessage: String?
    
    let amount: Double
    let token: String
    let recipientAddress: String
    let gasPrice: Double
    
    private var cancellables = Set<AnyCancellable>()
    
    init(amount: Double, token: String, recipientAddress: String, gasPrice: Double) {
        self.amount = amount
        self.token = token
        self.recipientAddress = recipientAddress
        self.gasPrice = gasPrice
    }
    
    func connectWallet() {
        isConnecting = true
        errorMessage = nil
        
        Task {
            do {
                try await WalletConnectService.shared.connectWallet()
                await MainActor.run {
                    self.isConnected = true
                    self.walletAddress = WalletConnectService.shared.walletAddress
                    self.isConnecting = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to connect wallet"
                    self.isConnecting = false
                }
            }
        }
    }
    
    func sendTransaction() {
        guard isConnected else { return }
        
        isSendingTransaction = true
        errorMessage = nil
        
        Task {
            do {
                let txHash = try await WalletConnectService.shared.sendTransaction(
                    to: recipientAddress,
                    amount: amount,
                    token: token,
                    gasPrice: gasPrice
                )
                await MainActor.run {
                    self.transactionHash = txHash
                    self.isSendingTransaction = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to send transaction"
                    self.isSendingTransaction = false
                }
            }
        }
    }
    
    func proceedToStatus() -> TxStatusViewModel? {
        guard let txHash = transactionHash else { return nil }
        return TxStatusViewModel(txHash: txHash)
    }
    
    func generateQRCode() -> UIImage? {
        let uri = "wc:1234567890abcdef@2?bridge=https://bridge.walletconnect.org&key=1234567890abcdef"
        return QRCodeService.shared.generateQRCode(from: uri)
    }
}


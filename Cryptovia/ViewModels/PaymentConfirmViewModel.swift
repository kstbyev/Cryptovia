//
//  PaymentConfirmViewModel.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI
import Combine

class PaymentConfirmViewModel: ObservableObject {
    @Published var cartItem: CartItem
    @Published var selectedToken = "ETH" // Default to ETH
    @Published var quote: Quote?
    @Published var gasOptions: [GasOption] = []
    @Published var selectedGasOption: GasOption?
    @Published var isLoadingQuote = false
    @Published var isLoadingGas = false
    @Published var errorMessage: String?
    @Published var showAddressWarning = false
    
    private var cancellables = Set<AnyCancellable>()
    
    let availableTokens = ["ETH", "USDT"]
    
    init(cartItem: CartItem) {
        self.cartItem = cartItem
        loadQuote()
        loadGasOptions()
        checkTrustedAddress()
    }
    
    func loadQuote() {
        isLoadingQuote = true
        errorMessage = nil
        
        Task {
            do {
                let quote = try await RateService.shared.createQuote(
                    fiatAmount: cartItem.totalFiatPrice,
                    cryptoSymbol: selectedToken
                )
                await MainActor.run {
                    self.quote = quote
                    self.isLoadingQuote = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to load exchange rate"
                    self.isLoadingQuote = false
                }
            }
        }
    }
    
    func loadGasOptions() {
        isLoadingGas = true
        
        Task {
            // In demo mode, use demo service
            let options = SecurityService.shared.isDemoModeEnabled() ?
                DemoPaymentService.shared.simulateGasOptions() :
                [
                    GasOption(speed: .slow, gasPrice: 15.0, estimatedTime: "5-10 min", costUSD: 0.75),
                    GasOption(speed: .medium, gasPrice: 25.0, estimatedTime: "1-3 min", costUSD: 1.25),
                    GasOption(speed: .fast, gasPrice: 60.0, estimatedTime: "<30 sec", costUSD: 3.0)
                ]
            
            await MainActor.run {
                self.gasOptions = options
                self.selectedGasOption = options.first(where: { $0.speed == .medium })
                self.isLoadingGas = false
                
                if let expensiveOption = options.first(where: { $0.costUSD >= 2.0 }) {
                    SecurityEventLogger.shared.log(
                        .highGasWarning,
                        details: "Gas option \(expensiveOption.displayName) cost \(expensiveOption.costUSD)"
                    )
                }
            }
        }
    }
    
    func selectToken(_ token: String) {
        selectedToken = token
        loadQuote()
    }
    
    func checkTrustedAddress() {
        // Mock seller address - in real app, this would be dynamic
        let sellerAddress = "0x1234567890123456789012345678901234567890"
        let trusted = SecurityService.shared.getTrustedAddresses()
        let isTrusted = trusted.contains(sellerAddress)
        showAddressWarning = !isTrusted
        
        if !isTrusted {
            SecurityEventLogger.shared.log(
                .untrustedAddress,
                details: "Untrusted seller address \(sellerAddress)"
            )
        }
    }
    
    func addToTrustedAddresses() {
        let sellerAddress = "0x1234567890123456789012345678901234567890"
        try? SecurityService.shared.addTrustedAddress(sellerAddress)
        showAddressWarning = false
    }
    
    func proceedToWalletConnect() -> WalletConnectViewModel? {
        guard let quote = quote, let gasOption = selectedGasOption else { return nil }
        
        return WalletConnectViewModel(
            amount: quote.cryptoAmount,
            token: selectedToken,
            recipientAddress: "0x1234567890123456789012345678901234567890", // Mock seller address
            gasPrice: gasOption.gasPrice
        )
    }
}

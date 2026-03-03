//
//  HistoryViewModel.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI
import Combine

class HistoryViewModel: ObservableObject {
    @Published var transactions: [TxRecord] = []
    @Published var selectedFilter: TxStatus?
    @Published var isAuthenticated = false
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadTransactions()
        checkAuthentication()
    }
    
    func loadTransactions() {
        transactions = HistoryStore.shared.filteredTransactions(status: selectedFilter)
    }
    
    func setFilter(_ status: TxStatus?) {
        selectedFilter = status
        loadTransactions()
    }
    
    func checkAuthentication() {
        if SecurityService.shared.isBiometricEnabled() {
            Task {
                do {
                    let authenticated = try await SecurityService.shared.authenticateUser()
                    await MainActor.run {
                        self.isAuthenticated = authenticated
                    }
                } catch {
                    await MainActor.run {
                        self.isAuthenticated = false
                    }
                }
            }
        } else {
            isAuthenticated = true
        }
    }
    
    func authenticate() {
        checkAuthentication()
    }
}

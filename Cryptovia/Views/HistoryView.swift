//
//  HistoryView.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI

struct HistoryView: View {
    @StateObject private var viewModel = HistoryViewModel()
    
    var body: some View {
        NavigationView {
            VStack {
                if !viewModel.isAuthenticated {
                    // Authentication Required
                    VStack(spacing: 24) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 64))
                            .foregroundColor(.gray)
                        
                        Text("Authentication Required")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Please authenticate to view your transaction history")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                        
                        Button("Authenticate") {
                            viewModel.authenticate()
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                    }
                    .padding()
                } else {
                    // Filter Buttons
                    HStack {
                        FilterButton(title: "All", isSelected: viewModel.selectedFilter == nil) {
                            viewModel.setFilter(nil)
                        }
                        
                        FilterButton(title: "Pending", isSelected: viewModel.selectedFilter == .pending) {
                            viewModel.setFilter(.pending)
                        }
                        
                        FilterButton(title: "Success", isSelected: viewModel.selectedFilter == .success) {
                            viewModel.setFilter(.success)
                        }
                        
                        FilterButton(title: "Failed", isSelected: viewModel.selectedFilter == .failed) {
                            viewModel.setFilter(.failed)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Transactions List
                    if viewModel.transactions.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "list.bullet")
                                .font(.system(size: 48))
                                .foregroundColor(.gray)
                            
                            Text("No transactions found")
                                .font(.title3)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 50)
                    } else {
                        List(viewModel.transactions) { transaction in
                            TransactionRow(transaction: transaction)
                        }
                    }
                }
            }
            .navigationTitle("Transaction History")
            .navigationBarItems(
                trailing:
                    HStack(spacing: 16) {
                        NavigationLink(destination: SecurityDashboardView()) {
                            Image(systemName: "shield.lefthalf.filled")
                        }
                        NavigationLink(destination: SecuritySettingsView()) {
                            Image(systemName: "gear")
                        }
                    }
            )
        }
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(isSelected ? .white : .blue)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color.clear)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.blue, lineWidth: 1)
                )
        }
    }
}

struct TransactionRow: View {
    let transaction: TxRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text("\(transaction.amount, specifier: "%.6f") \(transaction.token)")
                        .font(.headline)
                    
                    Text(transaction.address)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text(statusText)
                        .font(.subheadline)
                        .foregroundColor(statusColor)
                    
                    Text(transaction.timestamp, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if transaction.isDemo {
                Text("Demo Transaction")
                    .font(.caption)
                    .foregroundColor(.orange)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var statusText: String {
        switch transaction.status {
        case .pending: return "Pending"
        case .success: return "Success"
        case .failed: return "Failed"
        }
    }
    
    private var statusColor: Color {
        switch transaction.status {
        case .pending: return .orange
        case .success: return .green
        case .failed: return .red
        }
    }
}

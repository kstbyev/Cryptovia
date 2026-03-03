//
//  WalletConnectView.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI

struct TxStatusView: View {
    @ObservedObject var viewModel: TxStatusViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Status Icon
                ZStack {
                    Circle()
                        .fill(statusColor.opacity(0.2))
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: statusIcon)
                        .font(.system(size: 48))
                        .foregroundColor(statusColor)
                }
                
                // Status Text
                VStack(spacing: 8) {
                    Text(statusTitle)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text(statusMessage)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                }
                
                // Progress Bar for Confirmations
                if viewModel.status == .pending {
                    VStack(spacing: 16) {
                        ProgressView(value: Double(viewModel.confirmations), total: Double(viewModel.maxConfirmations))
                            .progressViewStyle(LinearProgressViewStyle())
                        
                        Text("\(viewModel.confirmations)/\(viewModel.maxConfirmations) Confirmations")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        if viewModel.isLoading {
                            Text("Checking status...")
                                .font(.caption)
                        }
                    }
                }
                
                // Transaction Hash
                VStack(alignment: .leading, spacing: 8) {
                    Text("Transaction Hash")
                        .font(.headline)
                    
                    Text(viewModel.txHash)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    Button("Copy Hash") {
                        UIPasteboard.general.string = viewModel.txHash
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(8)
                
                // Error Message
                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.subheadline)
                }
                
                Spacer()
                
                // Action Buttons
                if viewModel.canGoToHistory {
                    NavigationLink(destination: HistoryView()) {
                        Text("View History")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .font(.headline)
                    .foregroundColor(.blue)
                    .padding(.horizontal)
                }
            }
            .padding()
            .navigationTitle("Transaction Status")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
    
    private var statusColor: Color {
        switch viewModel.status {
        case .pending: return .orange
        case .success: return .green
        case .failed: return .red
        }
    }
    
    private var statusIcon: String {
        switch viewModel.status {
        case .pending: return "clock"
        case .success: return "checkmark.circle"
        case .failed: return "xmark.circle"
        }
    }
    
    private var statusTitle: String {
        switch viewModel.status {
        case .pending: return "Transaction Pending"
        case .success: return "Transaction Successful"
        case .failed: return "Transaction Failed"
        }
    }
    
    private var statusMessage: String {
        switch viewModel.status {
        case .pending: return "Your transaction is being processed on the blockchain. This may take a few minutes."
        case .success: return "Your payment has been successfully processed. The merchant will receive the funds shortly."
        case .failed: return "The transaction failed. Please check your wallet and try again."
        }
    }
}

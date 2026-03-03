//
//  WalletConnectView.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI

struct WalletConnectView: View {
    @ObservedObject var viewModel: WalletConnectViewModel
    @State private var showTxStatus = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Connection Status
                VStack(spacing: 16) {
                    if viewModel.isConnecting {
                        ProgressView("Connecting to wallet...")
                    } else if viewModel.isConnected {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Wallet Connected")
                                .font(.headline)
                        }
                        
                        if let address = viewModel.walletAddress {
                            Text("Address: \(address)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    } else {
                        VStack(spacing: 16) {
                            Image(systemName: "wallet.pass")
                                .font(.system(size: 48))
                                .foregroundColor(.blue)
                            
                            Text("Connect Your Wallet")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text("Scan the QR code with your WalletConnect-compatible wallet")
                                .multilineTextAlignment(.center)
                                .foregroundColor(.secondary)
                            
                            if let qrCode = viewModel.generateQRCode() {
                                Image(uiImage: qrCode)
                                    .resizable()
                                    .interpolation(.none)
                                    .scaledToFit()
                                    .frame(width: 200, height: 200)
                                    .cornerRadius(12)
                            }
                            
                            Button("Connect Wallet") {
                                viewModel.connectWallet()
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                        }
                    }
                }
                
                // Transaction Details
                if viewModel.isConnected {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Transaction Details")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        VStack(spacing: 8) {
                            HStack {
                                Text("Amount:")
                                Spacer()
                                Text("\(viewModel.amount, specifier: "%.6f") \(viewModel.token)")
                            }
                            
                            HStack {
                                Text("To:")
                                Spacer()
                                Text(viewModel.recipientAddress)
                                    .lineLimit(1)
                                    .font(.caption)
                            }
                            
                            HStack {
                                Text("Gas Price:")
                                Spacer()
                                Text("\(viewModel.gasPrice, specifier: "%.1f") gwei")
                            }
                        }
                        .font(.subheadline)
                        
                        if viewModel.isSendingTransaction {
                            ProgressView("Sending transaction...")
                        } else if let txHash = viewModel.transactionHash {
                            VStack(spacing: 8) {
                                Text("Transaction Sent!")
                                    .font(.headline)
                                    .foregroundColor(.green)
                                
                                Text("Hash: \(txHash)")
                                    .font(.caption)
                                    .lineLimit(1)
                                
                                Button("View Status") {
                                    showTxStatus = true
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.green)
                                .cornerRadius(12)
                            }
                        } else {
                            Button("Send Transaction") {
                                viewModel.sendTransaction()
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                
                // Error Message
                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.subheadline)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("WalletConnect")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showTxStatus) {
                if let statusVM = viewModel.proceedToStatus() {
                    TxStatusView(viewModel: statusVM)
                }
            }
        }
    }
}

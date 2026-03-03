//
//  PaymentConfirmView.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI

struct PaymentConfirmView: View {
    @ObservedObject var viewModel: PaymentConfirmViewModel
    @State private var showWalletConnect = false
    @Environment(\.presentationMode) var presentationMode

    private var canProceed: Bool {
        viewModel.quote != nil && viewModel.selectedGasOption != nil && !viewModel.showAddressWarning
    }
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.blue.opacity(0.03),
                    Color.purple.opacity(0.03),
                    Color.pink.opacity(0.02)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text("Confirm Payment")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 10)
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Order Summary Card
                        VStack(spacing: 20) {
                            HStack {
                                Image(systemName: "cart.fill")
                                    .font(.title2)
                                    .foregroundColor(.blue)
                                Text("Order Summary")
                                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                                Spacer()
                            }
                            
                            VStack(spacing: 12) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(viewModel.cartItem.product.name)
                                            .font(.system(size: 16, weight: .medium, design: .rounded))
                                        Text("$\(viewModel.cartItem.product.fiatPrice, specifier: "%.2f") each")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Text("x\(viewModel.cartItem.quantity)")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                }
                                
                                Divider()
                                
                                HStack {
                                    Text("Total Amount")
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                    Spacer()
                                    Text("$\(viewModel.cartItem.totalFiatPrice, specifier: "%.2f")")
                                        .font(.system(size: 20, weight: .bold, design: .rounded))
                                        .foregroundColor(.green)
                                }
                            }
                        }
                        .padding(24)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemBackground))
                                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
                        )
                        
                        // Token Selection Card
                        VStack(spacing: 20) {
                            HStack {
                                Image(systemName: "bitcoinsign.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.orange)
                                Text("Choose Payment Token")
                                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                                Spacer()
                            }
                            
                            // Token Picker
                            HStack(spacing: 12) {
                                ForEach(viewModel.availableTokens, id: \.self) { token in
                                    TokenButton(
                                        token: token,
                                        isSelected: viewModel.selectedToken == token,
                                        action: { viewModel.selectToken(token) }
                                    )
                                }
                            }
                            
                            // Exchange Rate
                            if viewModel.isLoadingQuote {
                                HStack(spacing: 12) {
                                    ProgressView()
                                        .tint(.blue)
                                    Text("Getting current rates...")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            } else if let quote = viewModel.quote {
                                VStack(spacing: 12) {
                                    HStack {
                                        Text("You will pay:")
                                            .font(.system(size: 16, design: .rounded))
                                        Spacer()
                                        Text("\(quote.cryptoAmount, specifier: "%.6f") \(quote.cryptoSymbol)")
                                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                                            .foregroundColor(.blue)
                                    }
                                    
                                    HStack {
                                        Text("Rate:")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                        Spacer()
                                        Text("1 \(quote.cryptoSymbol) = $\(quote.exchangeRate, specifier: "%.2f")")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    if quote.isFallback {
                                        HStack(spacing: 8) {
                                            Image(systemName: "exclamationmark.triangle.fill")
                                                .foregroundColor(.orange)
                                            Text("Using cached rate")
                                                .font(.caption)
                                                .foregroundColor(.orange)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(24)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemBackground))
                                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
                        )
                        
                        // Gas Options Card
                        VStack(spacing: 20) {
                            HStack {
                                Image(systemName: "speedometer")
                                    .font(.title2)
                                    .foregroundColor(.green)
                                Text("Transaction Speed")
                                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                                Spacer()
                            }
                            
                            if viewModel.isLoadingGas {
                                HStack(spacing: 12) {
                                    ProgressView()
                                        .tint(.green)
                                    Text("Calculating gas fees...")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(viewModel.gasOptions) { option in
                                        GasOptionRow(option: option, isSelected: viewModel.selectedGasOption?.speed == option.speed) {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                                viewModel.selectedGasOption = option
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(24)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemBackground))
                                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
                        )
                        
                        // Address Warning Card
                        if viewModel.showAddressWarning {
                            HStack(spacing: 16) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.title2)
                                    .foregroundColor(.orange)
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Untrusted Address")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundColor(.orange)
                                    
                                    Text("This address is not in your trusted list. Verify before proceeding.")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                    
                                    Button(action: viewModel.addToTrustedAddresses) {
                                        Text("Add to Trusted")
                                            .font(.system(size: 14, weight: .medium, design: .rounded))
                                            .foregroundColor(.blue)
                                    }
                                }
                                
                                Spacer()
                            }
                            .padding(20)
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(16)
                        }
                        
                        // Error Message Card
                        if let error = viewModel.errorMessage {
                            HStack(spacing: 16) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.red)
                                
                                Text(error)
                                    .font(.system(size: 14, design: .rounded))
                                    .foregroundColor(.red)
                                    .fixedSize(horizontal: false, vertical: true)
                                
                                Spacer()
                            }
                            .padding(20)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(16)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
                
                // Pay Button at Bottom
                VStack(spacing: 0) {
                    Divider()
                    
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            showWalletConnect = true
                        }
                    }) {
                        HStack {
                            Image(systemName: "creditcard.fill")
                                .font(.title2)
                            
                            Text("Proceed to Payment")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            canProceed ?
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.purple]),
                                startPoint: .leading,
                                endPoint: .trailing
                            ) :
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.gray.opacity(0.5)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                        )
                        .cornerRadius(16)
                        .shadow(color: canProceed ? Color.blue.opacity(0.3) : Color.clear, radius: 10, x: 0, y: 5)
                    }
                    .disabled(!canProceed)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                }
                .background(Color(.systemBackground))
            }
        }
        .sheet(isPresented: $showWalletConnect) {
            if let walletVM = viewModel.proceedToWalletConnect() {
                WalletConnectView(viewModel: walletVM)
            }
        }
    }
    
    struct TokenButton: View {
        let token: String
        let isSelected: Bool
        let action: () -> Void
        
        var body: some View {
            Button(action: action) {
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(isSelected ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: token.lowercased() == "eth" ? "bitcoinsign.circle.fill" : "dollarsign.circle.fill")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(isSelected ? .blue : .gray)
                    }
                    
                    Text(token)
                        .font(.system(size: 14, weight: isSelected ? .semibold : .regular, design: .rounded))
                        .foregroundColor(isSelected ? .blue : .primary)
                }
            }
            .frame(width: 70)
        }
    }
    
    struct GasOptionRow: View {
        let option: GasOption
        let isSelected: Bool
        let action: () -> Void
        
        var speedIcon: String {
            switch option.speed {
            case .slow: return "tortoise.fill"
            case .medium: return "hare.fill"
            case .fast: return "bolt.fill"
            }
        }
        
        var speedColor: Color {
            switch option.speed {
            case .slow: return .green
            case .medium: return .orange
            case .fast: return .red
            }
        }
        
        var body: some View {
            Button(action: action) {
                HStack(spacing: 16) {
                    // Speed Icon
                    ZStack {
                        Circle()
                            .fill(speedColor.opacity(0.2))
                            .frame(width: 40, height: 40)
                        
                        Image(systemName: speedIcon)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(speedColor)
                    }
                    
                    // Speed Info
                    VStack(alignment: .leading, spacing: 2) {
                        Text(option.displayName)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.primary)
                        
                        Text(option.estimatedTime)
                            .font(.system(size: 14, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    // Cost Info
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("$\(option.costUSD, specifier: "%.2f")")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.primary)
                        
                        Text("\(option.gasPrice, specifier: "%.0f") gwei")
                            .font(.system(size: 12, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    
                    // Selection Indicator
                    ZStack {
                        Circle()
                            .stroke(isSelected ? speedColor : Color.gray.opacity(0.3), lineWidth: 2)
                            .frame(width: 24, height: 24)
                        
                        if isSelected {
                            Circle()
                                .fill(speedColor)
                                .frame(width: 12, height: 12)
                        }
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? speedColor.opacity(0.1) : Color(.systemBackground))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(isSelected ? speedColor.opacity(0.3) : Color.gray.opacity(0.1), lineWidth: 1)
                        )
                )
            }
            .buttonStyle(.plain)
        }
    }
    
}

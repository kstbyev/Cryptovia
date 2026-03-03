//
//  SecuritySettingsView.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI

struct SecuritySettingsView: View {
    @StateObject private var viewModel = SecurityViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Authentication")) {
                    Toggle("Enable Face ID / PIN", isOn: $viewModel.isBiometricEnabled)
                        .onChange(of: viewModel.isBiometricEnabled) { _ in
                            viewModel.toggleBiometric()
                        }
                }
                
                Section(header: Text("Demo Mode")) {
                    Toggle("Enable Demo Mode", isOn: $viewModel.isDemoModeEnabled)
                        .onChange(of: viewModel.isDemoModeEnabled) { _ in
                            viewModel.toggleDemoMode()
                        }
                    
                    Text("Demo mode uses fake transactions for testing purposes")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Section(header: Text("Trusted Addresses")) {
                    ForEach(viewModel.trustedAddresses, id: \.self) { address in
                        HStack {
                            Text(address)
                                .font(.caption)
                                .lineLimit(1)
                            
                            Spacer()
                            
                            Button("Remove") {
                                viewModel.removeTrustedAddress(address)
                            }
                            .foregroundColor(.red)
                        }
                    }
                    
                    Button("Add Address") {
                        // In real app, show input dialog
                        let mockAddress = "0x\(UUID().uuidString.replacingOccurrences(of: "-", with: "").prefix(40))"
                        viewModel.addTrustedAddress(mockAddress)
                    }
                }
            }
            .navigationTitle("Security Settings")
        }
    }
}

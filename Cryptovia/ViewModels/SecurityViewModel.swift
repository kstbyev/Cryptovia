//
//  SecurityViewModel.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI
import Combine

class SecurityViewModel: ObservableObject {
    @Published var isBiometricEnabled = false
    @Published var isDemoModeEnabled = false
    @Published var trustedAddresses: [String] = []
    
    init() {
        loadSettings()
    }
    
    func loadSettings() {
        isBiometricEnabled = SecurityService.shared.isBiometricEnabled()
        isDemoModeEnabled = SecurityService.shared.isDemoModeEnabled()
        trustedAddresses = SecurityService.shared.getTrustedAddresses()
    }
    
    func toggleBiometric() {
        SecurityService.shared.setBiometricEnabled(!isBiometricEnabled)
        isBiometricEnabled.toggle()
    }
    
    func toggleDemoMode() {
        SecurityService.shared.setDemoModeEnabled(!isDemoModeEnabled)
        isDemoModeEnabled.toggle()
    }
    
    func addTrustedAddress(_ address: String) {
        try? SecurityService.shared.addTrustedAddress(address)
        trustedAddresses = SecurityService.shared.getTrustedAddresses()
    }
    
    func removeTrustedAddress(_ address: String) {
        // In real implementation, add remove method to SecurityService
        var addresses = trustedAddresses
        addresses.removeAll { $0 == address }
        // Save back - simplified
        trustedAddresses = addresses
    }
}

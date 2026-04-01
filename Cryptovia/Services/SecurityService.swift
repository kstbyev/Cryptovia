//
//  SecurityService.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import Foundation
import LocalAuthentication
import Security

class SecurityService {
    static let shared = SecurityService()
    
    private let serviceName = "com.cryptovia.app"
    
    // Face ID / PIN authentication
    func authenticateUser() async throws -> Bool {
        SecurityEventLogger.shared.log(.authAttempt, details: "History access requested")
        
        let context = LAContext()
        var error: NSError?
        
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            throw error ?? NSError(domain: "SecurityService", code: 1, userInfo: nil)
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Authenticate to access secure features") { success, error in
                if let error = error {
                    SecurityEventLogger.shared.log(.authFailed, details: error.localizedDescription)
                    continuation.resume(throwing: error)
                } else {
                    if success {
                        SecurityEventLogger.shared.log(.authSuccess, details: "Biometric authentication succeeded")
                    }
                    continuation.resume(returning: success)
                }
            }
        }
    }
    
    // Keychain operations
    func saveToKeychain(key: String, value: String) throws {
        let data = value.data(using: .utf8)!
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary) // Delete existing
        let status = SecItemAdd(query as CFDictionary, nil)
        
        guard status == errSecSuccess else {
            throw NSError(domain: "SecurityService", code: Int(status), userInfo: nil)
        }
    }
    
    func loadFromKeychain(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanTrue!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        guard status == errSecSuccess, let data = dataTypeRef as? Data else {
            return nil
        }
        
        return String(data: data, encoding: .utf8)
    }
    
    func deleteFromKeychain(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key
        ]
        
        SecItemDelete(query as CFDictionary)
    }
    
    // Whitelist management
    func getTrustedAddresses() -> [String] {
        guard let data = loadFromKeychain(key: "trusted_addresses"),
              let addresses = try? JSONDecoder().decode([String].self, from: Data(data.utf8)) else {
            return []
        }
        return addresses
    }
    
    func addTrustedAddress(_ address: String) throws {
        var addresses = getTrustedAddresses()
        if !addresses.contains(address) {
            addresses.append(address)
            let data = try JSONEncoder().encode(addresses)
            try saveToKeychain(key: "trusted_addresses", value: String(data: data, encoding: .utf8)!)
        }
    }
    
    func removeTrustedAddress(_ address: String) {
        var addresses = getTrustedAddresses()
        addresses.removeAll { $0 == address }
        
        guard let data = try? JSONEncoder().encode(addresses),
              let string = String(data: data, encoding: .utf8) else {
            return
        }
        
        try? saveToKeychain(key: "trusted_addresses", value: string)
    }
    
    // Security settings
    func isBiometricEnabled() -> Bool {
        loadFromKeychain(key: "biometric_enabled") == "true"
    }
    
    func setBiometricEnabled(_ enabled: Bool) {
        try? saveToKeychain(key: "biometric_enabled", value: enabled ? "true" : "false")
    }
    
    func isDemoModeEnabled() -> Bool {
        loadFromKeychain(key: "demo_mode") == "true"
    }
    
    func setDemoModeEnabled(_ enabled: Bool) {
        try? saveToKeychain(key: "demo_mode", value: enabled ? "true" : "false")
    }
}

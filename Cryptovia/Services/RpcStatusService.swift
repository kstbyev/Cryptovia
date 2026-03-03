//
//  RpcStatusService.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import Foundation

class RpcStatusService {
    static let shared = RpcStatusService()
    
    // Using Infura for mainnet, can be switched to testnet
    private var rpcURL: URL {
        let isDemo = SecurityService.shared.isDemoModeEnabled()
        if isDemo {
            // Goerli testnet
            return URL(string: "https://goerli.infura.io/v3/YOUR_INFURA_KEY")!
        } else {
            // Mainnet
            return URL(string: "https://mainnet.infura.io/v3/YOUR_INFURA_KEY")!
        }
    }
    
    func getTransactionStatus(txHash: String) async throws -> TxStatus {
        let requestBody: [String: Any] = [
            "jsonrpc": "2.0",
            "method": "eth_getTransactionReceipt",
            "params": [txHash],
            "id": 1
        ]
        
        let data = try JSONSerialization.data(withJSONObject: requestBody)
        var request = URLRequest(url: rpcURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = data
        
        let (responseData, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(RPCResponse.self, from: responseData)
        
        guard let receipt = response.result else {
            return .pending // Transaction not yet mined
        }
        
        // Check status: 0x1 = success, 0x0 = failed
        return receipt.status == "0x1" ? .success : .failed
    }
    
    func getConfirmations(txHash: String) async throws -> Int {
        // Simplified: in real implementation, compare with latest block
        return 1 // Mock implementation
    }
}

struct RPCResponse: Codable {
    let result: TransactionReceipt?
}

struct TransactionReceipt: Codable {
    let status: String
    // Other fields can be added as needed
}

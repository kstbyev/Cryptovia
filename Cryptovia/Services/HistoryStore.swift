//
//  HistoryStore.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import Foundation

class HistoryStore {
    static let shared = HistoryStore()
    
    private let historyKey = "transaction_history"
    
    func saveTransaction(_ record: TxRecord) {
        var records = loadTransactions()
        records.append(record)
        
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: historyKey)
        }
    }
    
    func loadTransactions() -> [TxRecord] {
        guard let data = UserDefaults.standard.data(forKey: historyKey),
              let records = try? JSONDecoder().decode([TxRecord].self, from: data) else {
            return []
        }
        return records.sorted(by: { $0.timestamp > $1.timestamp })
    }
    
    func updateTransactionStatus(txHash: String, status: TxStatus) {
        var records = loadTransactions()
        if let index = records.firstIndex(where: { $0.txHash == txHash }) {
            let oldRecord = records[index]
            let updatedRecord = TxRecord(
                id: oldRecord.id,
                amount: oldRecord.amount,
                token: oldRecord.token,
                address: oldRecord.address,
                status: status,
                timestamp: oldRecord.timestamp,
                txHash: oldRecord.txHash,
                isDemo: oldRecord.isDemo
            )
            records[index] = updatedRecord
            if let data = try? JSONEncoder().encode(records) {
                UserDefaults.standard.set(data, forKey: historyKey)
            }
        }
    }
    
    func filteredTransactions(status: TxStatus?) -> [TxRecord] {
        let all = loadTransactions()
        guard let status = status else { return all }
        return all.filter { $0.status == status }
    }
}

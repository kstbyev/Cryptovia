import Foundation

struct SecurityEvent: Codable, Identifiable {
    enum EventType: String, Codable {
        case authAttempt
        case authSuccess
        case authFailed
        case untrustedAddress
        case highGasWarning
        case txConfirmed
        case txFailed
    }
    
    let id: UUID
    let type: EventType
    let timestamp: Date
    let details: String
    
    init(type: EventType, details: String = "") {
        self.id = UUID()
        self.type = type
        self.timestamp = Date()
        self.details = details
    }
}

final class SecurityEventLogger {
    static let shared = SecurityEventLogger()
    
    private let storageKey = "security_events"
    private(set) var events: [SecurityEvent] = []
    
    private init() {
        load()
    }
    
    func log(_ type: SecurityEvent.EventType, details: String = "") {
        let event = SecurityEvent(type: type, details: details)
        events.append(event)
        save()
    }
    
    private func save() {
        guard let data = try? JSONEncoder().encode(events) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
    
    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let stored = try? JSONDecoder().decode([SecurityEvent].self, from: data) else {
            events = []
            return
        }
        events = stored
    }
    
    var authSuccessRate: Double {
        let attempts = events.filter { $0.type == .authAttempt }.count
        let successes = events.filter { $0.type == .authSuccess }.count
        guard attempts > 0 else { return 0 }
        return (Double(successes) / Double(attempts)) * 100.0
    }
    
    var untrustedAddressCount: Int {
        events.filter { $0.type == .untrustedAddress }.count
    }
    
    var highGasWarnings: Int {
        events.filter { $0.type == .highGasWarning }.count
    }
    
    var confirmedTransactions: Int {
        events.filter { $0.type == .txConfirmed }.count
    }
    
    var failedTransactions: Int {
        events.filter { $0.type == .txFailed }.count
    }
}


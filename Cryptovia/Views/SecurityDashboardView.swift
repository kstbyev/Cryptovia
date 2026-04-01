import SwiftUI

struct SecurityDashboardView: View {
    @State private var events: [SecurityEvent] = SecurityEventLogger.shared.events
    
    private var logger: SecurityEventLogger {
        SecurityEventLogger.shared
    }
    
    var body: some View {
        List {
            Section(header: Text("Authentication")) {
                StatRow(title: "Auth success rate", value: String(format: "%.0f%%", logger.authSuccessRate))
                StatRow(title: "Total auth attempts", value: "\(events.filter { $0.type == .authAttempt }.count)")
            }
            
            Section(header: Text("Threat detection")) {
                StatRow(title: "Untrusted addresses detected", value: "\(logger.untrustedAddressCount)")
                StatRow(title: "High gas warnings", value: "\(logger.highGasWarnings)")
            }
            
            Section(header: Text("Transactions")) {
                StatRow(title: "Confirmed transactions", value: "\(logger.confirmedTransactions)")
                StatRow(title: "Failed transactions", value: "\(logger.failedTransactions)")
            }
            
            Section(header: Text("Recent events")) {
                if events.isEmpty {
                    Text("No events logged yet")
                        .foregroundColor(.secondary)
                        .font(.caption)
                } else {
                    ForEach(events.sorted(by: { $0.timestamp > $1.timestamp })) { event in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(eventTitle(for: event.type))
                                .font(.subheadline)
                            if !event.details.isEmpty {
                                Text(event.details)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Text(event.timestamp, style: .time)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationTitle("Security Dashboard")
        .onAppear {
            events = SecurityEventLogger.shared.events
        }
    }
    
    private func eventTitle(for type: SecurityEvent.EventType) -> String {
        switch type {
        case .authAttempt: return "Auth attempt"
        case .authSuccess: return "Auth success"
        case .authFailed: return "Auth failed"
        case .untrustedAddress: return "Untrusted address"
        case .highGasWarning: return "High gas warning"
        case .txConfirmed: return "Transaction confirmed"
        case .txFailed: return "Transaction failed"
        }
    }
}

struct StatRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .font(.headline)
        }
    }
}


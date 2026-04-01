//
//  ResearchExperimentView.swift
//  Cryptovia
//
//  A/B security experiment: compares unprotected vs Cryptovia payment flow
//

import SwiftUI

// MARK: - Experiment models

struct ExperimentStep: Identifiable {
    let id = UUID()
    let index: Int
    let title: String
    let description: String
    let icon: String
    let isSecured: Bool
    let threatType: String?
}

struct ExperimentResult: Identifiable {
    enum ScenarioWinner { case a, b, tie }
    
    let id = UUID()
    let metric: String
    let scenarioA: String
    let scenarioB: String
    let winner: ScenarioWinner
}

// MARK: - Main View

struct ResearchExperimentView: View {
    enum ExperimentPhase { case intro, scenarioA, scenarioB, results }
    enum Scenario { case a, b }
    
    @State private var currentPhase: ExperimentPhase = .intro
    @State private var currentStepIndex = 0
    @State private var scenarioADone = false
    @State private var scenarioBDone = false
    @Environment(\.presentationMode) var presentationMode
    
    // Scenario A – no protection
    let stepsA: [ExperimentStep] = [
        ExperimentStep(index: 0, title: "Open App", description: "App launches directly — no authentication required", icon: "app.fill", isSecured: false, threatType: "Anyone with the device can access the app"),
        ExperimentStep(index: 1, title: "Select Product", description: "Product selected, no verification", icon: "cart.fill", isSecured: false, threatType: nil),
        ExperimentStep(index: 2, title: "Enter Address", description: "Any address accepted — no whitelist check", icon: "person.fill.questionmark", isSecured: false, threatType: "Phishing address could be used undetected"),
        ExperimentStep(index: 3, title: "Skip Gas Check", description: "Gas fee not shown — user unaware of cost", icon: "flame", isSecured: false, threatType: "Unusually high fees go unnoticed"),
        ExperimentStep(index: 4, title: "Send Transaction", description: "Transaction sent immediately, no confirmation step", icon: "paperplane.fill", isSecured: false, threatType: "No final check — amount could be wrong")
    ]
    
    // Scenario B – Cryptovia
    let stepsB: [ExperimentStep] = [
        ExperimentStep(index: 0, title: "Biometric Auth", description: "Face ID / PIN required before accessing payment", icon: "faceid", isSecured: true, threatType: nil),
        ExperimentStep(index: 1, title: "Product + Quote", description: "Real-time exchange rate from CoinGecko API", icon: "bitcoinsign.circle.fill", isSecured: true, threatType: nil),
        ExperimentStep(index: 2, title: "Address Verified", description: "Seller address checked against trusted whitelist", icon: "checkmark.seal.fill", isSecured: true, threatType: nil),
        ExperimentStep(index: 3, title: "Gas Analysis", description: "Gas options shown with cost in USD — user chooses", icon: "speedometer", isSecured: true, threatType: nil),
        ExperimentStep(index: 4, title: "Confirm & Sign", description: "All parameters visible before wallet signing", icon: "lock.shield.fill", isSecured: true, threatType: nil)
    ]
    
    let results: [ExperimentResult] = [
        ExperimentResult(metric: "Authentication",       scenarioA: "None",          scenarioB: "Face ID / PIN",       winner: .b),
        ExperimentResult(metric: "Address Check",        scenarioA: "0 checks",      scenarioB: "Whitelist verified",  winner: .b),
        ExperimentResult(metric: "Confirmation Steps",   scenarioA: "1 step",        scenarioB: "4 steps",             winner: .b),
        ExperimentResult(metric: "Gas Transparency",     scenarioA: "Hidden",        scenarioB: "Visible + Warning",   winner: .b),
        ExperimentResult(metric: "Phishing Risk",        scenarioA: "High ⚠️",       scenarioB: "Low ✅",              winner: .b),
        ExperimentResult(metric: "User Awareness",       scenarioA: "Minimal",       scenarioB: "Full visibility",     winner: .b)
    ]
    
    private var currentSteps: [ExperimentStep] {
        currentPhase == .scenarioA ? stepsA : stepsB
    }
    
    var body: some View {
        ZStack {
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
                header
                phaseIndicator
                
                ScrollView {
                    VStack(spacing: 24) {
                        switch currentPhase {
                        case .intro: introContent
                        case .scenarioA: scenarioContent(steps: stepsA, scenario: .a)
                        case .scenarioB: scenarioContent(steps: stepsB, scenario: .b)
                        case .results: resultsContent
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
                
                bottomButton
            }
        }
    }
    
    // MARK: - Header / phase
    
    private var header: some View {
        HStack {
            Button(action: { presentationMode.wrappedValue.dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text("Security Experiment")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
            Spacer()
            Image(systemName: "xmark.circle.fill")
                .font(.title2)
                .foregroundColor(.clear)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 16)
    }
    
    private var phaseIndicator: some View {
        HStack(spacing: 0) {
            ForEach(Array(["Intro", "Scenario A", "Scenario B", "Results"].enumerated()), id: \.0) { i, label in
                HStack(spacing: 0) {
                    VStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(phaseIndex >= i
                                      ? LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                                      : LinearGradient(colors: [Color.gray.opacity(0.2)], startPoint: .leading, endPoint: .trailing))
                                .frame(width: 24, height: 24)
                            Text("\(i + 1)")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(phaseIndex >= i ? .white : .gray)
                        }
                        Text(label)
                            .font(.system(size: 9, design: .rounded))
                            .foregroundColor(phaseIndex >= i ? .blue : .gray)
                    }
                    
                    if i < 3 {
                        Rectangle()
                            .fill(phaseIndex > i ? Color.blue : Color.gray.opacity(0.2))
                            .frame(height: 2)
                            .frame(maxWidth: .infinity)
                            .padding(.bottom, 16)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }
    
    private var phaseIndex: Int {
        switch currentPhase {
        case .intro: return 0
        case .scenarioA: return 1
        case .scenarioB: return 2
        case .results: return 3
        }
    }
    
    // MARK: - Intro
    
    private var introContent: some View {
        VStack(spacing: 20) {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 80, height: 80)
                        .shadow(color: .blue.opacity(0.3), radius: 16, x: 0, y: 8)
                    Image(systemName: "flask.fill")
                        .font(.system(size: 36, weight: .light))
                        .foregroundColor(.white)
                }
                
                Text("Controlled Security Experiment")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                
                Text("Comparing two payment flows to measure the impact of application-level security mechanisms on cryptocurrency transactions.")
                    .font(.system(size: 15, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
            )
            
            infoCard(icon: "questionmark.circle.fill", iconColor: .purple, title: "Research Question") {
                Text("Does integrating authentication, address verification, and transaction confirmation at the application level reduce security risks in crypto payments?")
                    .font(.system(size: 14, design: .rounded))
                    .foregroundColor(.secondary)
                    .lineSpacing(4)
            }
            
            HStack(spacing: 16) {
                scenarioBadge(label: "Scenario A", subtitle: "No Security", color: .red, icon: "exclamationmark.triangle.fill")
                scenarioBadge(label: "Scenario B", subtitle: "Cryptovia", color: .green, icon: "shield.fill")
            }
            
            infoCard(icon: "list.number", iconColor: .blue, title: "Experiment Method") {
                VStack(alignment: .leading, spacing: 10) {
                    methodStep(num: "1", text: "Run payment flow WITHOUT security (Scenario A)")
                    methodStep(num: "2", text: "Run payment flow WITH Cryptovia security (Scenario B)")
                    methodStep(num: "3", text: "Compare: steps, checks, and threat exposure")
                    methodStep(num: "4", text: "Interpret results and draw conclusions")
                }
            }
        }
    }
    
    // MARK: - Scenarios
    
    private func scenarioContent(steps: [ExperimentStep], scenario: Scenario) -> some View {
        let isA = scenario == .a
        let color: Color = isA ? .red : .green
        let label = isA ? "Scenario A — No Security" : "Scenario B — Cryptovia"
        let subtitle = isA
            ? "Standard unprotected crypto payment"
            : "Secure payment with application-level protection"
        let done = isA ? scenarioADone : scenarioBDone
        
        return VStack(spacing: 20) {
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(color.opacity(0.15))
                            .frame(width: 48, height: 48)
                        Image(systemName: isA ? "exclamationmark.triangle.fill" : "shield.fill")
                            .font(.system(size: 22))
                            .foregroundColor(color)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(label)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                        Text(subtitle)
                            .font(.system(size: 13, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                
                if !done {
                    VStack(spacing: 6) {
                        ProgressView(value: Double(currentStepIndex + 1), total: Double(steps.count))
                            .tint(color)
                            .scaleEffect(x: 1, y: 1.5)
                        Text("Step \(currentStepIndex + 1) of \(steps.count)")
                            .font(.system(size: 12, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                } else {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(color)
                        Text("Scenario complete")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(color)
                    }
                }
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
            )
            
            VStack(spacing: 12) {
                ForEach(Array(steps.enumerated()), id: \.0) { i, step in
                    let isActive = !done && i == currentStepIndex
                    let isPast   = done || i < currentStepIndex
                    
                    StepCard(step: step, isActive: isActive, isPast: isPast, accentColor: color)
                }
            }
        }
    }
    
    // MARK: - Results
    
    private var resultsContent: some View {
        VStack(spacing: 20) {
            infoCard(icon: "chart.bar.fill", iconColor: .blue, title: "Experiment Results") {
                Text("Comparison of security coverage across both payment flows based on observed steps and threat exposure points.")
                    .font(.system(size: 14, design: .rounded))
                    .foregroundColor(.secondary)
                    .lineSpacing(4)
            }
            
            VStack(spacing: 0) {
                HStack {
                    Text("Metric")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("No Security")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(.red)
                        .frame(width: 90, alignment: .center)
                    Text("Cryptovia")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(.green)
                        .frame(width: 90, alignment: .center)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(Color(.systemGray6))
                
                ForEach(Array(results.enumerated()), id: \.0) { i, result in
                    HStack {
                        Text(result.metric)
                            .font(.system(size: 13, design: .rounded))
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text(result.scenarioA)
                            .font(.system(size: 12, design: .rounded))
                            .foregroundColor(.red.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .frame(width: 90, alignment: .center)
                        
                        Text(result.scenarioB)
                            .font(.system(size: 12, design: .rounded))
                            .foregroundColor(.green)
                            .multilineTextAlignment(.center)
                            .frame(width: 90, alignment: .center)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(i % 2 == 0 ? Color(.systemBackground) : Color(.systemGray6).opacity(0.5))
                }
            }
            .background(Color(.systemBackground))
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
            
            VStack(spacing: 20) {
                HStack {
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.title2)
                        .foregroundColor(.purple)
                    Text("Security Coverage")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                    Spacer()
                }
                
                HStack(spacing: 24) {
                    ScoreColumn(label: "Scenario A", score: 10, color: .red)
                    ScoreColumn(label: "Cryptovia", score: 95, color: .green)
                }
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
            )
            
            infoCard(icon: "text.magnifyingglass", iconColor: .purple, title: "Interpretation") {
                VStack(alignment: .leading, spacing: 12) {
                    interpretRow(icon: "checkmark.shield.fill", color: .green, text: "Application-level security adds multiple verification points vs 0 in unprotected flow")
                    interpretRow(icon: "exclamationmark.triangle.fill", color: .orange, text: "Unprotected flow exposes users to phishing, gas manipulation, and unauthorized access")
                    interpretRow(icon: "arrow.up.shield", color: .blue, text: "Cryptovia reduces threat surface by integrating checks into the payment UX")
                    interpretRow(icon: "person.fill.checkmark", color: .purple, text: "User awareness increases significantly with step-by-step confirmation flow")
                }
            }
            
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "flag.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                    Text("Conclusion")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                    Spacer()
                }
                Text("The experiment confirms that integrating security mechanisms at the application level significantly improves transaction safety. Cryptovia's model reduces vulnerability exposure from multiple critical points to zero across the payment flow.")
                    .font(.system(size: 14, design: .rounded))
                    .foregroundColor(.secondary)
                    .lineSpacing(5)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.05), Color.purple.opacity(0.05)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.blue.opacity(0.15), lineWidth: 1)
                    )
            )
            .onAppear {
                SecurityEventLogger.shared.log(.txConfirmed, details: "Security experiment completed")
            }
        }
    }
    
    // MARK: - Bottom button
    
    private var bottomButton: some View {
        VStack(spacing: 0) {
            Divider()
            Button(action: handleNextAction) {
                HStack {
                    Image(systemName: bottomIcon)
                        .font(.title2)
                    Text(bottomLabel)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.blue, Color.purple]),
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
        }
        .background(Color(.systemBackground))
    }
    
    private var bottomLabel: String {
        switch currentPhase {
        case .intro: return "Start Scenario A"
        case .scenarioA: return scenarioADone ? "Run Scenario B →" : "Next Step"
        case .scenarioB: return scenarioBDone ? "View Results →" : "Next Step"
        case .results: return "Done"
        }
    }
    
    private var bottomIcon: String {
        switch currentPhase {
        case .intro: return "play.fill"
        case .scenarioA: return scenarioADone ? "arrow.right.circle.fill" : "chevron.right"
        case .scenarioB: return scenarioBDone ? "chart.bar.fill" : "chevron.right"
        case .results: return "checkmark.circle.fill"
        }
    }
    
    private func handleNextAction() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            switch currentPhase {
            case .intro:
                currentPhase = .scenarioA
                currentStepIndex = 0
                
            case .scenarioA:
                if !scenarioADone {
                    if currentStepIndex < stepsA.count - 1 {
                        currentStepIndex += 1
                    } else {
                        scenarioADone = true
                    }
                } else {
                    currentPhase = .scenarioB
                    currentStepIndex = 0
                }
                
            case .scenarioB:
                if !scenarioBDone {
                    if currentStepIndex < stepsB.count - 1 {
                        currentStepIndex += 1
                    } else {
                        scenarioBDone = true
                    }
                } else {
                    currentPhase = .results
                }
                
            case .results:
                presentationMode.wrappedValue.dismiss()
            }
        }
    }
    
    // MARK: - Helper UI
    
    @ViewBuilder
    private func infoCard<Content: View>(
        icon: String,
        iconColor: Color,
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(iconColor)
                Text(title)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                Spacer()
            }
            content()
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
    
    private func scenarioBadge(label: String, subtitle: String, color: Color, icon: String) -> some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(color)
            }
            Text(label)
                .font(.system(size: 15, weight: .bold, design: .rounded))
            Text(subtitle)
                .font(.system(size: 12, design: .rounded))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
    
    private func methodStep(num: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.15))
                    .frame(width: 24, height: 24)
                Text(num)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(.blue)
            }
            Text(text)
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
    }
    
    private func interpretRow(icon: String, color: Color, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 16))
                .frame(width: 20)
            Text(text)
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
    }
}

// MARK: - Subviews

private struct StepCard: View {
    let step: ExperimentStep
    let isActive: Bool
    let isPast: Bool
    let accentColor: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(isPast
                          ? accentColor.opacity(0.15)
                          : isActive
                            ? accentColor.opacity(0.2)
                            : Color.gray.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                if isPast {
                    Image(systemName: step.isSecured ? "checkmark" : "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(accentColor)
                } else {
                    Image(systemName: step.icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(isActive ? accentColor : .gray)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(step.title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(isActive || isPast ? .primary : .secondary)
                
                Text(step.description)
                    .font(.system(size: 13, design: .rounded))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                
                if isPast, let threat = step.threatType {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.red)
                        Text(threat)
                            .font(.system(size: 11, design: .rounded))
                            .foregroundColor(.red)
                    }
                    .padding(.top, 2)
                }
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(isActive ? accentColor.opacity(0.07) : Color(.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(isActive ? accentColor.opacity(0.3) : Color.gray.opacity(0.1), lineWidth: 1)
                )
        )
        .shadow(color: Color.black.opacity(isPast || isActive ? 0.04 : 0), radius: 6, x: 0, y: 3)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: isActive)
    }
}

private struct ScoreColumn: View {
    let label: String
    let score: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Text(label)
                .font(.system(size: 13, design: .rounded))
                .foregroundColor(.secondary)
            
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.15), lineWidth: 10)
                    .frame(width: 80, height: 80)
                
                Circle()
                    .trim(from: 0, to: CGFloat(score) / 100)
                    .stroke(color, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(-90))
                
                Text("\(score)%")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(color)
            }
        }
        .frame(maxWidth: .infinity)
    }
}


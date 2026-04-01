//
//  ProductDetailView.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI

struct ProductDetailView: View {
    @ObservedObject var viewModel: ProductDetailViewModel
    @State private var showPaymentConfirm = false
    @Environment(\.presentationMode) var presentationMode

    private var productIcon: String {
        switch viewModel.product.category {
        case .electronics:
            if viewModel.product.name.lowercased().contains("iphone") {
                return "iphone.gen3"
            } else if viewModel.product.name.lowercased().contains("macbook") {
                return "laptopcomputer"
            } else if viewModel.product.name.lowercased().contains("ipad") {
                return "tablet"
            } else if viewModel.product.name.lowercased().contains("airpods") || viewModel.product.name.lowercased().contains("head") {
                return "headphones"
            } else if viewModel.product.name.lowercased().contains("watch") {
                return "applewatch"
            } else {
                return "gearshape"
            }
        case .digital:
            if viewModel.product.name.lowercased().contains("gift") {
                return "gift.fill"
            } else if viewModel.product.name.lowercased().contains("spotify") {
                return "music.note.list"
            } else if viewModel.product.name.lowercased().contains("course") {
                return "graduationcap.fill"
            } else if viewModel.product.name.lowercased().contains("ticket") {
                return "ticket.fill"
            } else {
                return "creditcard.fill"
            }
        }
    }

    private var gradientColors: [Color] {
        switch viewModel.product.category {
        case .electronics:
            return [Color.blue.opacity(0.8), Color.purple.opacity(0.6)]
        case .digital:
            return [Color.green.opacity(0.8), Color.teal.opacity(0.6)]
        }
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

                    Text("Product Details")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))

                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 10)

                ScrollView {
                    VStack(spacing: 32) {
                        // Product Icon
                        ZStack {
                            Circle()
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: gradientColors),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                .frame(width: 150, height: 150)
                                .shadow(color: gradientColors.first?.opacity(0.3) ?? Color.black.opacity(0.1),
                                       radius: 20, x: 0, y: 10)

                            Image(systemName: productIcon)
                                .font(.system(size: 60, weight: .light))
                                .foregroundColor(.white)
                                .shadow(radius: 4)
                        }
                        .padding(.top, 20)

                        // Product Info
                        VStack(spacing: 24) {
                            VStack(spacing: 12) {
                                Text(viewModel.product.name)
                                    .font(.system(size: 32, weight: .bold, design: .rounded))
                                    .multilineTextAlignment(.center)

                                Text(viewModel.product.description)
                                    .font(.system(size: 16, design: .rounded))
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .lineSpacing(4)
                            }

                            // Price Card
                            VStack(spacing: 8) {
                                Text("Price per item")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)

                                Text("$\(viewModel.product.fiatPrice, specifier: "%.2f")")
                                    .font(.system(size: 36, weight: .bold, design: .rounded))
                                    .foregroundColor(.green)
                            }
                            .padding(24)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
                            )

                            // Quantity Selector
                            VStack(spacing: 16) {
                                Text("Quantity")
                                    .font(.system(size: 18, weight: .semibold, design: .rounded))

                                HStack(spacing: 20) {
                                    QuantityButton(icon: "minus", action: viewModel.decreaseQuantity, disabled: viewModel.quantity <= 1)

                                    ZStack {
                                        Circle()
                                            .fill(Color.blue.opacity(0.1))
                                            .frame(width: 60, height: 60)

                                        Text("\(viewModel.quantity)")
                                            .font(.system(size: 24, weight: .bold, design: .rounded))
                                            .foregroundColor(.blue)
                                    }
                                    .frame(width: 60, height: 60)

                                    QuantityButton(icon: "plus", action: viewModel.increaseQuantity, disabled: false)
                                }
                            }

                            // Total Card
                            VStack(spacing: 8) {
                                Text("Total Amount")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)

                                Text("$\(viewModel.cartItem.totalFiatPrice, specifier: "%.2f")")
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                    .foregroundColor(.green)
                            }
                            .padding(24)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                }

                // Pay Button
                VStack(spacing: 0) {
                    Divider()

                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            showPaymentConfirm = true
                        }
                    }) {
                        HStack {
                            Image(systemName: "bitcoinsign.circle.fill")
                                .font(.title2)

                            Text("Pay with Crypto")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.purple]),
                                startPoint: .leading,
                                endPoint: .trailing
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
        }
        .sheet(isPresented: $showPaymentConfirm) {
            PaymentConfirmView(viewModel: viewModel.proceedToPayment())
        }
    }
}

struct QuantityButton: View {
    let icon: String
    let action: () -> Void
    let disabled: Bool

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(disabled ? Color.gray.opacity(0.2) : Color.blue.opacity(0.1))
                    .frame(width: 44, height: 44)

                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(disabled ? .gray : .blue)
            }
        }
        .disabled(disabled)
        .frame(width: 44, height: 44)
    }
}

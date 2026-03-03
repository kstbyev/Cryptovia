//
//  CatalogView.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI

struct CatalogView: View {
    @StateObject private var viewModel = CatalogViewModel()
    @State private var selectedProduct: Product?

    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.blue.opacity(0.05),
                        Color.purple.opacity(0.05),
                        Color.pink.opacity(0.03)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 8) {
                        Text("🛍️ Cryptovia")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)

                        Text("Secure Crypto Payments")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 10)

                    if viewModel.isLoading {
                        VStack(spacing: 20) {
                            ProgressView()
                                .scaleEffect(1.5)
                                .tint(.blue)
                            Text("Loading products...")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        ScrollView {
                            LazyVGrid(
                                columns: [
                                    GridItem(.flexible(), spacing: 16),
                                    GridItem(.flexible(), spacing: 16)
                                ],
                                spacing: 16
                            ) {
                                ForEach(viewModel.products) { product in
                                    ProductCard(product: product)
                                        .onTapGesture {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                                selectedProduct = product
                                            }
                                        }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                        }
                    }
                }

                if let error = viewModel.errorMessage {
                    VStack {
                        Spacer()
                        Text(error)
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.red.opacity(0.9))
                            .cornerRadius(12)
                            .shadow(radius: 8)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $selectedProduct) { product in
                ProductDetailView(viewModel: viewModel.selectProduct(product))
                    .transition(.move(edge: .bottom))
            }
        }
        .navigationViewStyle(.stack)
    }
}

struct ProductCard: View {
    let product: Product

    private var productIcon: String {
        switch product.name.lowercased() {
        case let name where name.contains("coffee"):
            return "cup.and.saucer.fill"
        case let name where name.contains("book"):
            return "book.fill"
        case let name where name.contains("headphone"):
            return "headphones"
        default:
            return "gift.fill"
        }
    }

    private var gradientColors: [Color] {
        switch product.name.lowercased() {
        case let name where name.contains("coffee"):
            return [Color.orange.opacity(0.7), Color.brown.opacity(0.5)]
        case let name where name.contains("book"):
            return [Color.blue.opacity(0.7), Color.purple.opacity(0.5)]
        case let name where name.contains("headphone"):
            return [Color.green.opacity(0.7), Color.teal.opacity(0.5)]
        default:
            return [Color.pink.opacity(0.7), Color.purple.opacity(0.5)]
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Icon and gradient background
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(LinearGradient(
                        gradient: Gradient(colors: gradientColors),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(height: 100)
                    .shadow(color: gradientColors.first?.opacity(0.3) ?? Color.black.opacity(0.1), radius: 8, x: 0, y: 4)

                Image(systemName: productIcon)
                    .font(.system(size: 40, weight: .light))
                    .foregroundColor(.white)
                    .shadow(radius: 2)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(product.name)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)
                    .lineLimit(1)

                Text(product.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack {
                    Text("$\(product.fiatPrice, specifier: "%.2f")")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.green)

                    Spacer()

                    Image(systemName: "chevron.right.circle.fill")
                        .foregroundColor(.blue.opacity(0.6))
                        .font(.system(size: 16))
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 6)
        )
        .scaleEffect(1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: true)
    }
}

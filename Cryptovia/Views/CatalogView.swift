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
    @State private var showExperiment = false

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
                        Text("🎧 Cryptovia Tech Store")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)

                        Text("Electronics & digital goods — pay with crypto")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 8)

                    // Research experiment banner
                    Button(action: { showExperiment = true }) {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [.purple, .blue],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 44, height: 44)
                                Image(systemName: "flask.fill")
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundColor(.white)
                            }

                            VStack(alignment: .leading, spacing: 3) {
                                Text("Security Experiment")
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    .foregroundColor(.primary)
                                Text("Compare protected vs unprotected payment flow")
                                    .font(.system(size: 12, design: .rounded))
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemBackground))
                                .shadow(color: Color.purple.opacity(0.12), radius: 10, x: 0, y: 4)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.purple.opacity(0.15), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)

                    // Category filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            CategoryFilterButton(
                                title: "All",
                                isSelected: viewModel.selectedCategory == nil
                            ) {
                                viewModel.selectCategory(nil)
                            }

                            ForEach(ProductCategory.allCases) { category in
                                CategoryFilterButton(
                                    title: category.displayName,
                                    isSelected: viewModel.selectedCategory == category
                                ) {
                                    viewModel.selectCategory(category)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 4)
                    }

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
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing:
                NavigationLink(destination: HistoryView()) {
                    Image(systemName: "clock.fill")
                        .foregroundColor(.blue)
                }
            )
            .sheet(item: $selectedProduct) { product in
                ProductDetailView(viewModel: viewModel.selectProduct(product))
                    .transition(.move(edge: .bottom))
            }
            .sheet(isPresented: $showExperiment) {
                ResearchExperimentView()
            }
        }
        .navigationViewStyle(.stack)
    }
}

struct ProductCard: View {
    let product: Product

    private var productIcon: String {
        switch product.category {
        case .electronics:
            if product.name.lowercased().contains("iphone") {
                return "iphone.gen3"
            } else if product.name.lowercased().contains("macbook") {
                return "laptopcomputer"
            } else if product.name.lowercased().contains("ipad") {
                return "tablet"
            } else if product.name.lowercased().contains("airpods") || product.name.lowercased().contains("head") {
                return "headphones"
            } else if product.name.lowercased().contains("watch") {
                return "applewatch"
            } else {
                return "gearshape"
            }
        case .digital:
            if product.name.lowercased().contains("gift") {
                return "gift.fill"
            } else if product.name.lowercased().contains("spotify") {
                return "music.note.list"
            } else if product.name.lowercased().contains("course") {
                return "graduationcap.fill"
            } else if product.name.lowercased().contains("ticket") {
                return "ticket.fill"
            } else {
                return "creditcard.fill"
            }
        }
    }

    private var gradientColors: [Color] {
        switch product.category {
        case .electronics:
            return [Color.blue.opacity(0.8), Color.purple.opacity(0.6)]
        case .digital:
            return [Color.green.opacity(0.8), Color.teal.opacity(0.6)]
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
    }
}

struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(isSelected ? .white : .blue)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.blue : Color.white.opacity(0.9))
                )
                .overlay(
                    Capsule()
                        .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                )
        }
    }
}


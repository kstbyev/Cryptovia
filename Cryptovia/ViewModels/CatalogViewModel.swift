//
//  CatalogViewModel.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI
import Combine

class CatalogViewModel: ObservableObject {
    @Published var allProducts: [Product] = []
    @Published var selectedCategory: ProductCategory?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    init() {
        loadProducts()
    }
    
    var products: [Product] {
        guard let category = selectedCategory else {
            return allProducts
        }
        return allProducts.filter { $0.category == category }
    }
    
    func loadProducts() {
        isLoading = true
        errorMessage = nil
        
        // In real app, this would load from API or database
        // For demo, using mock data
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.allProducts = Product.mockProducts
            self?.isLoading = false
        }
    }
    
    func selectProduct(_ product: Product) -> ProductDetailViewModel {
        ProductDetailViewModel(product: product)
    }
    
    func selectCategory(_ category: ProductCategory?) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.9)) {
            selectedCategory = category
        }
    }
}

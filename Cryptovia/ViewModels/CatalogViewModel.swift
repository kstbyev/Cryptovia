//
//  CatalogViewModel.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI
import Combine

class CatalogViewModel: ObservableObject {
    @Published var products: [Product] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    init() {
        loadProducts()
    }
    
    func loadProducts() {
        isLoading = true
        errorMessage = nil
        
        // In real app, this would load from API or database
        // For demo, using mock data
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.products = Product.mockProducts
            self?.isLoading = false
        }
    }
    
    func selectProduct(_ product: Product) -> ProductDetailViewModel {
        ProductDetailViewModel(product: product)
    }
}

//
//  ProductDetailViewModel.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI
import Combine

class ProductDetailViewModel: ObservableObject {
    @Published var product: Product
    @Published var quantity = 1
    @Published var isLoading = false
    
    var cartItem: CartItem {
        CartItem(product: product, quantity: quantity)
    }
    
    init(product: Product) {
        self.product = product
    }
    
    func increaseQuantity() {
        quantity += 1
    }
    
    func decreaseQuantity() {
        if quantity > 1 {
            quantity -= 1
        }
    }
    
    func proceedToPayment() -> PaymentConfirmViewModel {
        PaymentConfirmViewModel(cartItem: cartItem)
    }
}

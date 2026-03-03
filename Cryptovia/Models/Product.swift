//
//  Product.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import Foundation

struct Product: Identifiable, Codable {
    let id: UUID
    let name: String
    let description: String
    let fiatPrice: Double // USD
    let imageURL: URL?
    
    init(id: UUID = UUID(), name: String, description: String, fiatPrice: Double, imageURL: URL? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.fiatPrice = fiatPrice
        self.imageURL = imageURL
    }
    
    // Mock data for demo
    static let mockProducts: [Product] = [
        Product(name: "Coffee", description: "Fresh brewed coffee", fiatPrice: 5.0),
        Product(name: "Book", description: "Programming book", fiatPrice: 25.0),
        Product(name: "Headphones", description: "Wireless headphones", fiatPrice: 100.0)
    ]
}

//
//  Product.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import Foundation

enum ProductCategory: String, Codable, CaseIterable, Identifiable {
    case electronics
    case digital
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .electronics: return "Electronics"
        case .digital: return "Digital & Gifts"
        }
    }
}

struct Product: Identifiable, Codable {
    let id: UUID
    let name: String
    let description: String
    let fiatPrice: Double // USD
    let imageURL: URL?
    let category: ProductCategory
    
    init(
        id: UUID = UUID(),
        name: String,
        description: String,
        fiatPrice: Double,
        imageURL: URL? = nil,
        category: ProductCategory
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.fiatPrice = fiatPrice
        self.imageURL = imageURL
        self.category = category
    }
    
    // Demo catalog: electronics + digital/gift items
    static let mockProducts: [Product] = [
        // Electronics
        Product(
            name: "iPhone 15 Pro",
            description: "128 GB, Titanium, flagship smartphone",
            fiatPrice: 1199,
            category: .electronics
        ),
        Product(
            name: "iPad Air",
            description: "11\" Liquid Retina, Wi‑Fi, 256 GB",
            fiatPrice: 899,
            category: .electronics
        ),
        Product(
            name: "MacBook Air M3",
            description: "13\" Apple M3, 16 GB RAM, 512 GB SSD",
            fiatPrice: 1799,
            category: .electronics
        ),
        Product(
            name: "AirPods Pro",
            description: "Wireless noise‑cancelling earbuds",
            fiatPrice: 279,
            category: .electronics
        ),
        Product(
            name: "Apple Watch",
            description: "Smart watch with fitness tracking",
            fiatPrice: 399,
            category: .electronics
        ),
        Product(
            name: "USB‑C Accessories Set",
            description: "Charger, cable and hub for Mac & iPad",
            fiatPrice: 129,
            category: .electronics
        ),
        
        // Digital & gifts
        Product(
            name: "Apple Gift Card",
            description: "Digital gift card for App Store & Apple services",
            fiatPrice: 100,
            category: .digital
        ),
        Product(
            name: "Spotify Premium",
            description: "12‑month music subscription",
            fiatPrice: 120,
            category: .digital
        ),
        Product(
            name: "Online Swift Course",
            description: "Access to a full Swift & SwiftUI course",
            fiatPrice: 149,
            category: .digital
        ),
        Product(
            name: "NFT Event Ticket",
            description: "Digital access pass stored as NFT",
            fiatPrice: 89,
            category: .digital
        )
    ]
}


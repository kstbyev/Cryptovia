//
//  QRCodeService.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import UIKit
import CoreImage.CIFilterBuiltins

class QRCodeService {
    static let shared = QRCodeService()
    
    private let context = CIContext()
    private let filter = CIFilter.qrCodeGenerator()
    
    func generateQRCode(from string: String) -> UIImage? {
        let data = Data(string.utf8)
        filter.setValue(data, forKey: "inputMessage")
        
        guard let outputImage = filter.outputImage,
              let cgImage = context.createCGImage(outputImage, from: outputImage.extent) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage)
    }
}


//
//  Extensions.swift
//  LoadImageFromGallery
//
//  Created by Sachin Mann on 2026-01-19.
//

import UIKit

extension UIImage {
    func resizedToExactPixels(width: Int, height: Int) -> UIImage {
        let size = CGSize(width: width, height: height)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }
    }
}

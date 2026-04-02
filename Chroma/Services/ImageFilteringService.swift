//
//  Untitled.swift
//  Chroma
//
//  Created by Евгения Максимова on 22.12.2025.
//

import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins
import Combine

final class ImageFilteringService {
    static let shared = ImageFilteringService()
    
    private let context = CIContext()
    private let filterQueue = DispatchQueue(label: "ImageFilteringService.filterQueue", qos: .userInitiated)
    
    private init() {}

    func filteredImagePublisher(image: UIImage, intensity: Double) -> AnyPublisher<UIImage, Never> {
        Just((image, intensity))
            .subscribe(on: filterQueue)
            .map { [weak self] image, intensity in
                self?.applyCinematicFilter(to: image, intencsity: intensity) ?? image
            }
            .eraseToAnyPublisher()
    }
    
    func applyCinematicFilter(to image: UIImage, intencsity: Double) -> UIImage {
        guard let inputCIImage = CIImage(image: image) else { return image }
        
        let colorControls = CIFilter.colorControls()
        colorControls.inputImage = inputCIImage
        colorControls.saturation = Float(1.0 + 0.35 * intencsity)
        colorControls.contrast = Float(1.0 + 0.25 * intencsity)
        colorControls.brightness = Float(-0.03 * intencsity)
        
        guard let controlled = colorControls.outputImage else { return image }
        
        let vignette = CIFilter.vignette()
        vignette.inputImage = controlled
        vignette.intensity = Float(0.9 * intencsity)
        
        
        guard let outputCIImage = vignette.outputImage else { return image }
        
        guard let cgImage = context.createCGImage(outputCIImage, from: outputCIImage.extent) else { return image }
        
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
}

//
//  ImageResizeViewModel.swift
//  LoadImageFromGallery
//
//  Created by Sachin Mann on 2026-01-19.
//

import UIKit
import PhotosUI
import CoreData

final class ImageResizeViewModel {

    // MARK: - Callbacks
    var onImageSaved: (() -> Void)?
    var onProgressUpdate: ((Int, Int) -> Void)? // (current, total) for progress

    // MARK: - Process Images
    func processImages(_ results: [PHPickerResult]) {
        let total = results.count
        DispatchQueue.global(qos: .userInitiated).async {
            for (index, item) in results.enumerated() {
                autoreleasepool {
                    if item.itemProvider.canLoadObject(ofClass: UIImage.self) {
                        let semaphore = DispatchSemaphore(value: 0)
                        item.itemProvider.loadObject(ofClass: UIImage.self) { object, _ in
                            if let image = object as? UIImage {
                                let resized = image.resizedToExactPixels(width: 300, height: 400)
                                self.saveImageToCoreData(resized)
                                self.saveToGallery(resized) // Optional
                                DispatchQueue.main.async {
                                    self.onProgressUpdate?(index + 1, total)
                                }
                            }
                            semaphore.signal()
                        }
                        semaphore.wait()
                    }
                }
            }
            DispatchQueue.main.async { self.onImageSaved?() }
        }
    }

    // MARK: - Core Data Save
    private func saveImageToCoreData(_ image: UIImage) {
        guard let data = image.jpegData(compressionQuality: 0.9) else { return }
        let savedImage = SavedImage(context: CoreDataManager.shared.context)
        savedImage.id = UUID()
        savedImage.imageData = data
        savedImage.createdAt = Date()
        CoreDataManager.shared.saveContext()
    }

    // MARK: - Optional: Save to Photos
    private func saveToGallery(_ image: UIImage) {
        PHPhotoLibrary.requestAuthorization { status in
            guard status == .authorized || status == .limited else { return }
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            })
        }
    }
}

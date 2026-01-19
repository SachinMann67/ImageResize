//
//  ImageResizeViewController.swift
//  LoadImageFromGallery
//
//  Created by Sachin Mann on 2026-01-19.
//

import UIKit
import PhotosUI

final class ImageResizeViewController: UIViewController {
    private var selectedImages: [UIImage] = []
    @IBOutlet weak var progressLabel: UILabel!
    private let viewModel = ImageResizeViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewModelCallbacks()
    }
    
    private func setupViewModelCallbacks() {
        viewModel.onProgressUpdate = { current, total in
            print("Processing image \(current) of \(total)")
            DispatchQueue.main.async {
                self.progressLabel.text = "Processing image \(current) of \(total)"
                
            }
        }
        viewModel.onImageSaved = {
            let alert = UIAlertController(title: "Done", message: "All images processed and saved!", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self.present(alert, animated: true)
        }
    }
    
    // MARK: - Pick Images
    @IBAction func pickImagesTapped(_ sender: UIButton) {
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.filter = .images
        config.selectionLimit = 0 // Multiple
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }
}

    // MARK: - PHPicker Delegate
extension ImageResizeViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        viewModel.processImages(results)
    }
}


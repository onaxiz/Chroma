//
//  EditorViewModel.swift
//  Chroma
//
//  Created by Евгения Максимова on 02.04.2026.
//

import UIKit
import Combine

@MainActor
final class EditorViewModel: ObservableObject {
    @Published var intensity: Double
    @Published private(set) var filteredImage: UIImage?
    let originalImage: UIImage

    private let service: ImageFilteringService
    private var cancellables = Set<AnyCancellable>()

    init(image: UIImage, intensity: Double = 0.7, service: ImageFilteringService = .shared) {
        self.originalImage = image
        self.intensity = intensity
        self.service = service

        bind()
    }

    private func bind() {
        $intensity
            .removeDuplicates()
            .map { [service, originalImage] intensity in
                service.filteredImagePublisher(image: originalImage, intensity: intensity)
            }
            .switchToLatest()
            .receive(on: RunLoop.main)
            .sink { [weak self] image in
                self?.filteredImage = image
            }
            .store(in: &cancellables)
    }
}

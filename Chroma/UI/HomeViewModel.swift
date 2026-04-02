//
//  HomeViewModel.swift
//  Chroma
//
//  Created by Евгения Максимова on 02.04.2026.
//

import UIKit
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var selectedImage: UIImage?
    @Published var shouldOpenEditor = false

    private let imageSubject = PassthroughSubject<UIImage?, Never>()
    private var cancellables = Set<AnyCancellable>()

    init() {
        bind()
    }

    func setSelectedImage(_ image: UIImage?) {
        imageSubject.send(image)
    }

    private func bind() {
        imageSubject
            .receive(on: RunLoop.main)
            .sink { [weak self] image in
                self?.selectedImage = image
                self?.shouldOpenEditor = (image != nil)
            }
            .store(in: &cancellables)
    }
}

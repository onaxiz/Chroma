//
//  HomeView.swift
//  Chroma
//
//  Created by Евгения Максимова on 21.12.2025.
//

import SwiftUI
#if canImport(PhotosUI)
import PhotosUI
#endif

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 16) {
                    Spacer()
                    
                    VStack(spacing: 8) {
                        Text("CHROMA")
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundStyle(.white)
                        
                        Text("cinematic moods for photos")
                            .font(.system(size: 15))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    
                    Spacer()
                    
                    if #available(iOS 16.0, *) {
                        PhotosPickerSection { image in
                            viewModel.setSelectedImage(image)
                        }
                        .padding(.horizontal, 20)
                    } else {
                        Text("Выбор фото доступен на iOS 16+")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    
                    Text("Фильтры работают офлайн")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.6))
                        .padding(.bottom, 18)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $viewModel.shouldOpenEditor) {
                if let selectedImage = viewModel.selectedImage {
                    EditorView(image: selectedImage)
                }
            }
        }
    }
}

#if canImport(PhotosUI)
@available(iOS 16.0, *)
private struct PhotosPickerSection: View {
    @State private var selectedItem: PhotosPickerItem?
    let onImage: (UIImage?) -> Void

    var body: some View {
        PhotosPicker(selection: $selectedItem, matching: .images) {
            Text("Выбрать фото")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.white)
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: 16,
                        style: .continuous
                    )
                )
        }
        .onChange(of: selectedItem) { newValue in
            guard let newValue else { return }
            Task {
                if let data = try? await newValue.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    onImage(image)
                } else {
                    onImage(nil)
                }
            }
        }
    }
}
#endif

#Preview {
    HomeView()
}

//
//  EditorView.swift
//  Chroma
//
//  Created by Евгения Максимова on 21.12.2025.
//

import SwiftUI

struct EditorView: View {
    @StateObject private var viewModel: EditorViewModel

    init(image: UIImage) {
        _viewModel = StateObject(wrappedValue: EditorViewModel(image: image))
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 12) {
                Image(uiImage: viewModel.filteredImage ?? viewModel.originalImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipShape(RoundedRectangle(
                        cornerRadius: 20,
                        style: .continuous)
                    )
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                
                VStack(spacing: 10) {
                    TappableSlider(value: $viewModel.intensity, range: 0.0...1.0)
                        .tint(.white)
                        .padding(.horizontal, 20)
                    
                    Text("Интенсивность")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding(.bottom, 18)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    EditorView(image: UIImage(systemName: "photo")!)
        .preferredColorScheme(.dark)
}

private struct TappableSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>

    var body: some View {
        GeometryReader { proxy in
            Slider(value: $value, in: range)
                .contentShape(Rectangle())
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            let width = max(proxy.size.width, 1)
                            let location = min(max(gesture.location.x, 0), width)
                            let percent = location / width
                            let newValue = range.lowerBound + percent * (range.upperBound - range.lowerBound)
                            value = newValue
                        }
                )
        }
        .frame(height: 36)
    }
}

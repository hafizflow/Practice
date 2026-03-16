//
//  LoadPhoto.swift
//  Practice
//
//  Created by Hafizur Rahman on 16/3/26.
//

import PhotosUI
import SwiftUI

struct LoadPhoto: View {
    @State private var pickerItems =  [PhotosPickerItem]()
    @State private var selectedImages = [Image]()
    
    var body: some View {
        VStack {
            PhotosPicker(selection: $pickerItems, maxSelectionCount: 3, matching: .any(of: [.images, .not(.screenshots)])) {
                Image(systemName: "photo")
            }
            
            ScrollView {
                ForEach(0..<selectedImages.count, id: \.self) { i in
                    selectedImages[i]
                        .resizable()
                        .scaledToFit()
                }
            }
            
        }
        .onChange(of: pickerItems) {
            Task {
                selectedImages.removeAll()
                
                for item in pickerItems {
                    if let loadImage = try await item.loadTransferable(type: Image.self) {
                        selectedImages.append(loadImage)
                    }
                }
            }
        }
    }
}

#Preview {
    LoadPhoto()
}

//
//  ContentView.swift
//  Practice
//
//  Created by Hafizur Rahman on 16/3/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        let demo = Image(.demo)
        
        VStack {
            Image(.demo)
                .resizable()
                .scaledToFit()
                
            
            
            ShareLink(item: demo, preview: SharePreview("Demo", image: demo))
        }
        .padding()
    }
}

#Preview {
    ContentView()
}





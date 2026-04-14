//
//  PracticeApp.swift
//  Practice
//
//  Created by Hafizur Rahman on 16/3/26.
//

import SwiftUI

@main
struct PracticeApp: App {
    var body: some Scene {
        WindowGroup {
            CryptoApp()
                .preferredColorScheme(.dark)
                .tint(.white)
        }
    }
}

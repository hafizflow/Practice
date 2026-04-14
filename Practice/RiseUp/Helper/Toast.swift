//
//  Toast.swift
//  Practice
//
//  Created by Hafizur Rahman on 20/3/26.
//

import SwiftUI

// MARK: - Toast Model
struct ToastData: Equatable {
    let id: UUID = UUID()
    let icon: String
    let title: String
    var duration: Double = 3.0

    static func == (lhs: ToastData, rhs: ToastData) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Toast View
struct ToastView: View {
    let data: ToastData

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: data.icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)

            Text(data.title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .clipShape(Capsule())
        .glassEffect(.regular.interactive())
    }
}

// MARK: - Toast Modifier
struct ToastModifier: ViewModifier {
    @Binding var toast: ToastData?
    @State private var task: Task<Void, Never>?

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let toast {
                    ToastView(data: toast)
                        .padding(.bottom, 114)
                        .transition(
                            .move(edge: .bottom)
                            .combined(with: .opacity)
                        )
                        .onChange(of: toast) { _, newToast in
                            reschedule(for: newToast)
                        }
                        .onAppear {
                            reschedule(for: toast)
                        }
                        .onDisappear {
                            task?.cancel()
                            task = nil
                        }
                        .zIndex(999)
                }
            }
            .animation(.spring(duration: 0.5, bounce: 0.3), value: toast)
    }

    // MARK: - Private
    private func reschedule(for toast: ToastData) {
        task?.cancel()
        task = Task {
            try? await Task.sleep(for: .seconds(toast.duration))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.spring(duration: 0.4)) {
                    self.toast = nil
                }
            }
        }
    }
}

// MARK: - View Extension
extension View {
    func toast(_ toast: Binding<ToastData?>) -> some View {
        modifier(ToastModifier(toast: toast))
    }
}



// ----- Use guide ----- //

/*
    @State private var toast: ToastData? = nil

    Button("Show Toast") {
        withAnimation {
            toast = ToastData(icon: "alarm.fill", title: "Alarm set • Rings in 1h 30m")
        }
    }

    .toast($toast)
*/

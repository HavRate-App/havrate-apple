import Foundation
import Observation
import SwiftUI

struct ToastItem: Identifiable, Equatable {
    let id = UUID()
    let message: String
    let systemImage: String
}

@Observable
final class ToastManager {
    private(set) var currentToast: ToastItem?
    private var dismissTask: Task<Void, Never>?

    func show(_ message: String, systemImage: String = "checkmark.circle.fill") {
        dismissTask?.cancel()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
            currentToast = ToastItem(message: message, systemImage: systemImage)
        }
        dismissTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.1))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.22)) {
                self?.currentToast = nil
            }
        }
    }

    func dismiss() {
        dismissTask?.cancel()
        withAnimation(.easeOut(duration: 0.2)) {
            currentToast = nil
        }
    }
}

import SwiftUI

struct FlashingUnitSuffix: View {
    let text: String
    let flashTrigger: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHighlighted = false
    @State private var pulseOpacity: Double = 1.0

    var body: some View {
        Text(text)
            .fontWeight(isHighlighted ? .bold : .medium)
            .foregroundStyle(isHighlighted ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            .scaleEffect(isHighlighted && !reduceMotion ? 1.22 : 1.0)
            .opacity(reduceMotion ? 1.0 : pulseOpacity)
            .task(id: flashTrigger) {
                guard flashTrigger > 0 else { return }
                if reduceMotion {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        isHighlighted = true
                    }
                    try? await Task.sleep(for: .milliseconds(360))
                    guard !Task.isCancelled else { return }
                    withAnimation(.easeOut(duration: 0.24)) {
                        isHighlighted = false
                    }
                    return
                }

                isHighlighted = true
                pulseOpacity = 0.25
                withAnimation(.easeInOut(duration: 0.14)) {
                    pulseOpacity = 1.0
                }
                try? await Task.sleep(for: .milliseconds(140))
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.09)) {
                    pulseOpacity = 0.35
                }
                try? await Task.sleep(for: .milliseconds(90))
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.12)) {
                    pulseOpacity = 1.0
                }
                try? await Task.sleep(for: .milliseconds(120))
                guard !Task.isCancelled else { return }
                withAnimation(.easeOut(duration: 0.22)) {
                    isHighlighted = false
                }
            }
    }
}

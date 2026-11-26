import SwiftUI

struct SanitizedTextField: View {
    let prompt: String
    let value: String
    let onCommitInput: (String) -> String

    @State private var draft: String

    init(
        _ prompt: String,
        value: String,
        onCommitInput: @escaping (String) -> String
    ) {
        self.prompt = prompt
        self.value = value
        self.onCommitInput = onCommitInput
        self._draft = State(initialValue: value)
    }

    var body: some View {
        TextField(prompt, text: $draft)
            .textFieldStyle(.plain)
            .onChange(of: draft) { _, newValue in
                if newValue == value { return }
                let sanitized = onCommitInput(newValue)
                if draft != sanitized {
                    draft = sanitized
                }
            }
            .onChange(of: value) { _, newValue in
                if draft != newValue {
                    draft = newValue
                }
            }
            .onAppear {
                if draft != value {
                    draft = value
                }
            }
    }
}

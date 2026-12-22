import SwiftUI

struct KeyboardSheet: View {
    @EnvironmentObject var client: LGWebOSClient
    @Environment(\.dismiss) private var dismiss
    @State private var text: String = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("Open a search or text box on the TV first, then type below.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                TextField("Type text for TV...", text: $text)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .submitLabel(.send)
                    .onSubmit { sendText() }

                HStack(spacing: 12) {
                    RemotePillButton(title: "Backspace", icon: "delete.left") {
                        client.deleteCharacters(count: 1)
                    }
                    RemotePillButton(title: "Enter", icon: "return") {
                        client.sendEnterKey()
                    }
                    RemotePillButton(title: "Send", icon: "paperplane.fill", background: .accentColor) {
                        sendText()
                    }
                }

                Spacer()
            }
            .padding()
            .navigationTitle("TV Keyboard")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func sendText() {
        guard !text.isEmpty else { return }
        client.insertText(text, replace: false)
        text = ""
    }
}

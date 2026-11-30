import SwiftUI

struct ChatView: View {
    @State private var channels: [RelayClient.Channel] = []
    @State private var status = "Connecting…"
    @State private var draft = ""
    @State private var messages: [String] = []

    var body: some View {
        NavigationStack {
            VStack {
                Text(status).font(.footnote).foregroundStyle(.secondary)
                List(messages, id: \.self) { Text($0) }
                HStack {
                    TextField("Message open channel 1", text: $draft)
                        .textFieldStyle(.roundedBorder)
                    Button("Send") { Task { await send() } }
                        .disabled(draft.isEmpty)
                }
                .padding()
            }
            .navigationTitle("Chat")
            .task { await connect() }
        }
    }

    private func connect() async {
        do {
            _ = try await RelayClient.shared.register()
            channels = try await RelayClient.shared.channels()
            status = "Registered as \(Identity.shared.fingerprint) · \(channels.count) channels"
            await refresh()
        } catch {
            status = "Relay unreachable: \(error.localizedDescription)"
        }
    }

    private func refresh() async {
        guard let pulled = try? await RelayClient.shared.pull(channelId: "open:1", after: 0) else { return }
        messages = pulled.compactMap { msg in
            guard let data = Data(base64Encoded: msg.ciphertext),
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let text = obj["text"] as? String else { return nil }
            return text
        }
    }

    private func send() async {
        let envelope: [String: Any] = ["t": "text", "text": draft]
        guard let blob = try? JSONSerialization.data(withJSONObject: envelope) else { return }
        try? await RelayClient.shared.post(channelId: "open:1", blob: blob)
        draft = ""
        await refresh()
    }
}

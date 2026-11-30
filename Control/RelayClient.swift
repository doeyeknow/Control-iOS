import Foundation
import CryptoKit

/// Client for the Control Relay (relay.eyeknow.app), protocol v1.
/// Every request is signed: METHOD\nPATH\nBODY-HASH\nTIMESTAMP.
final class RelayClient {
    static let shared = RelayClient()
    private let base = URL(string: "https://relay.eyeknow.app")!

    struct Channel: Decodable, Identifiable {
        let id: String
        let open: Bool
        let creator: String
        let memberCount: Int
        let lastSeq: Int
    }

    struct Message: Decodable, Identifiable {
        var id: Int { seq }
        let seq: Int
        let sender: String
        let clientMsgId: String
        let ciphertext: String
        let createdAt: String
    }

    private struct ChannelsResponse: Decodable { let channels: [Channel] }
    private struct MessagesResponse: Decodable {
        let channelId: String
        let nextAfter: Int
        let messages: [Message]
    }

    private func signedRequest(method: String, path: String, body: Data?) throws -> URLRequest {
        let timestamp = String(Int(Date().timeIntervalSince1970 * 1000))
        let bodyHash = SHA256.hash(data: body ?? Data()).map { String(format: "%02x", $0) }.joined()
        let payload = "\(method)\n\(path)\n\(bodyHash)\n\(timestamp)"
        let signature = try Identity.shared.sign(Data(payload.utf8))
        var request = URLRequest(url: URL(string: base.absoluteString + path)!)
        request.httpMethod = method
        request.httpBody = body
        request.setValue(Identity.shared.publicKeyString, forHTTPHeaderField: "x-relay-pubkey")
        request.setValue(timestamp, forHTTPHeaderField: "x-relay-timestamp")
        request.setValue(signature.base64URLEncodedString(), forHTTPHeaderField: "x-relay-signature")
        if body != nil { request.setValue("application/json", forHTTPHeaderField: "Content-Type") }
        return request
    }

    @discardableResult
    func register() async throws -> Bool {
        let body = try JSONSerialization.data(withJSONObject: ["pubkey": Identity.shared.publicKeyString])
        let request = try signedRequest(method: "POST", path: "/v1/devices", body: body)
        let (_, response) = try await URLSession.shared.data(for: request)
        return (response as? HTTPURLResponse).map { $0.statusCode == 200 || $0.statusCode == 201 } ?? false
    }

    func channels() async throws -> [Channel] {
        let request = try signedRequest(method: "GET", path: "/v1/channels", body: nil)
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(ChannelsResponse.self, from: data).channels
    }

    func pull(channelId: String, after: Int) async throws -> [Message] {
        let encoded = channelId.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? channelId
        let path = "/v1/channels/\(encoded)/messages?after=\(after)"
        let request = try signedRequest(method: "GET", path: path, body: nil)
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(MessagesResponse.self, from: data).messages
    }

    /// Open channels may carry unencrypted posts; private channels must be
    /// AES-256-GCM sealed with the channel key before this is called.
    func post(channelId: String, blob: Data) async throws {
        let encoded = channelId.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? channelId
        let body = try JSONSerialization.data(withJSONObject: [
            "clientMsgId": UUID().uuidString,
            "ciphertext": blob.base64EncodedString()
        ])
        let request = try signedRequest(method: "POST", path: "/v1/channels/\(encoded)/messages", body: body)
        _ = try await URLSession.shared.data(for: request)
    }
}

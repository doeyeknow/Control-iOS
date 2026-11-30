import Foundation
import CryptoKit

/// Control identity: an Ed25519 keypair generated on the device.
/// The private key never leaves the phone. Same identity model as Android.
final class Identity {
    static let shared = Identity()

    private let keychainKey = "app.control.ios.identitySeed"
    private(set) var privateKey: Curve25519.Signing.PrivateKey

    private init() {
        if let seed = KeychainStore.load(keychainKey),
           let key = try? Curve25519.Signing.PrivateKey(rawRepresentation: seed) {
            privateKey = key
        } else {
            let key = Curve25519.Signing.PrivateKey()
            KeychainStore.save(keychainKey, key.rawRepresentation)
            privateKey = key
        }
    }

    /// Relay public-key encoding: base64url without padding, 43 chars.
    var publicKeyString: String {
        privateKey.publicKey.rawRepresentation.base64URLEncodedString()
    }

    /// Short fingerprint shown in the UI: first 8 bytes of SHA-256(pubkey), hex.
    var fingerprint: String {
        let digest = SHA256.hash(data: privateKey.publicKey.rawRepresentation)
        return digest.prefix(8).map { String(format: "%02x", $0) }.joined()
    }

    func sign(_ data: Data) throws -> Data {
        try privateKey.signature(for: data)
    }
}

enum KeychainStore {
    static func save(_ key: String, _ data: Data) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    static func load(_ key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess else { return nil }
        return item as? Data
    }
}

extension Data {
    func base64URLEncodedString() -> String {
        base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}

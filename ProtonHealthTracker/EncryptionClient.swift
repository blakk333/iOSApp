import Foundation
import ComposableArchitecture
import CryptoKit

@DependencyClient
public struct EncryptionClient {
    public var encrypt: (_ data: Data) throws -> Data
    public var decrypt: (_ data: Data) throws -> Data
}

extension EncryptionClient: DependencyKey {
    public static let liveValue = Self(
        encrypt: { data in
            // Mock encryption using CryptoKit
            // In a real app, this key would be securely stored in the Keychain.
            let key = SymmetricKey(size: .bits256)
            let sealedBox = try AES.GCM.seal(data, using: key)
            return sealedBox.combined ?? data
        },
        decrypt: { data in
            // Mock decryption using CryptoKit
            let key = SymmetricKey(size: .bits256)
            let sealedBox = try AES.GCM.SealedBox(combined: data)
            return try AES.GCM.open(sealedBox, using: key)
        }
    )
    
    public static let testValue = Self(
        encrypt: { $0 },
        decrypt: { $0 }
    )
}

extension DependencyValues {
    public var encryptionClient: EncryptionClient {
        get { self[EncryptionClient.self] }
        set { self[EncryptionClient.self] = newValue }
    }
}

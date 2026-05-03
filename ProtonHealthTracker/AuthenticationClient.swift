import Foundation
import ComposableArchitecture
import LocalAuthentication

@DependencyClient
public struct AuthenticationClient {
    public var authenticate: (_ reason: String) async throws -> Bool
}

extension AuthenticationClient: DependencyKey {
    public static let liveValue = Self(
        authenticate: { reason in
            let context = LAContext()
            var error: NSError?
            
            // Check if biometric authentication is possible
            guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
                throw AuthenticationError.biometryNotAvailable
            }
            
            return try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)
        }
    )
    
    public static let testValue = Self(
        authenticate: { _ in true }
    )
}

public enum AuthenticationError: Error, Equatable {
    case biometryNotAvailable
    case authenticationFailed
}

extension DependencyValues {
    public var authenticationClient: AuthenticationClient {
        get { self[AuthenticationClient.self] }
        set { self[AuthenticationClient.self] = newValue }
    }
}

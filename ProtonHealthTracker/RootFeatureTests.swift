import ComposableArchitecture
import XCTest
@testable import ProtonHealthTracker // Adjust based on your target name

@MainActor
final class RootFeatureTests: XCTestCase {
    
    func testAuthenticationSuccess() async {
        let store = TestStore(initialState: RootFeature.State()) {
            RootFeature()
        } withDependencies: {
            $0.authenticationClient.authenticate = { _ in true }
        }
        
        await store.send(.unlockButtonTapped)
        
        await store.receive(\.authenticationResponse.success) {
            $0.isUnlocked = true
        }
    }
    
    func testAuthenticationFailure() async {
        let store = TestStore(initialState: RootFeature.State()) {
            RootFeature()
        } withDependencies: {
            $0.authenticationClient.authenticate = { _ in throw AuthenticationError.authenticationFailed }
        }
        
        await store.send(.unlockButtonTapped)
        
        await store.receive(\.authenticationResponse.failure) {
            $0.alert = AlertState { TextState("Authentication failed. Please try again.") }
        }
    }
    
    func testAddSymptom() async {
        let store = TestStore(initialState: RootFeature.State(isUnlocked: true)) {
            RootFeature()
        } withDependencies: {
            $0.encryptionClient.encrypt = { $0 } // Mock transparent encryption
            $0.uuid = .incrementing
            $0.date.now = Date(timeIntervalSince1970: 0)
        }
        
        await store.send(.addSymptom(mood: .excellent, cycleDay: 14, notes: "Feeling great")) {
            $0.symptoms.append(
                Symptom(
                    id: UUID(0),
                    date: Date(timeIntervalSince1970: 0),
                    mood: .excellent,
                    cycleDay: 14,
                    notes: "Feeling great"
                )
            )
        }
    }
    
    func testLockApp() async {
        let store = TestStore(initialState: RootFeature.State(isUnlocked: true)) {
            RootFeature()
        }
        
        await store.send(.lockApp) {
            $0.isUnlocked = false
        }
    }
}

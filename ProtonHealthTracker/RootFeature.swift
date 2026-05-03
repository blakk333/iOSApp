import Foundation
import ComposableArchitecture

@Reducer
public struct RootFeature {
    @ObservableState
    public struct State: Equatable {
        public var isUnlocked: Bool = false
        public var symptoms: [Symptom] = []
        @Presents public var alert: AlertState<Action.Alert>?
        
        public init(isUnlocked: Bool = false, symptoms: [Symptom] = []) {
            self.isUnlocked = isUnlocked
            self.symptoms = symptoms
        }
    }
    
    public enum Action: Equatable {
        case onAppear
        case unlockButtonTapped
        case authenticationResponse(Result<Bool, AuthenticationError>)
        case addSymptom(mood: Mood, cycleDay: Int, notes: String)
        case lockApp
        case alert(PresentationAction<Alert>)
        
        @CasePathable
        public enum Alert: Equatable {
            case dismissed
        }
    }
    
    @Dependency(\.authenticationClient) var authenticationClient
    @Dependency(\.encryptionClient) var encryptionClient
    
    public init() {}
    
    public var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                // Potentially load initial data
                return .none
                
            case .unlockButtonTapped:
                return .run { send in
                    do {
                        let success = try await self.authenticationClient.authenticate("Access your Proton Health Tracker")
                        await send(.authenticationResponse(.success(success)))
                    } catch let error as AuthenticationError {
                        await send(.authenticationResponse(.failure(error)))
                    } catch {
                        await send(.authenticationResponse(.failure(.authenticationFailed)))
                    }
                }
                
            case let .authenticationResponse(.success(isUnlocked)):
                state.isUnlocked = isUnlocked
                if !isUnlocked {
                    state.alert = AlertState { TextState("Authentication failed") }
                }
                return .none
                
            case let .authenticationResponse(.failure(error)):
                let message: String
                switch error {
                case .biometryNotAvailable:
                    message = "Biometric authentication is not available on this device."
                case .authenticationFailed:
                    message = "Authentication failed. Please try again."
                }
                state.alert = AlertState { TextState(message) }
                return .none
                
            case let .addSymptom(mood, cycleDay, notes):
                @Dependency(\.uuid) var uuid
                @Dependency(\.date.now) var now
                let symptom = Symptom(id: uuid(), date: now, mood: mood, cycleDay: cycleDay, notes: notes)
                
                // Demonstrate encryption before "saving"
                if let data = try? JSONEncoder().encode(symptom),
                   let _ = try? self.encryptionClient.encrypt(data) {
                    // In a real app we would save the encryptedData to a secure local store.
                    // For the prototype we just append to the state array.
                    state.symptoms.append(symptom)
                }
                
                return .none
                
            case .lockApp:
                state.isUnlocked = false
                return .none
                
            case .alert:
                return .none
            }
        }
        .ifLet(\.$alert, action: \.alert)
    }
}

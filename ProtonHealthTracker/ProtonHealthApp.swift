import SwiftUI
import ComposableArchitecture

@main
struct ProtonHealthApp: App {
    static let store = Store(initialState: RootFeature.State()) {
        RootFeature()
    }
    
    var body: some Scene {
        WindowGroup {
            RootView(store: ProtonHealthApp.store)
        }
    }
}

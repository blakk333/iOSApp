import SwiftUI
import ComposableArchitecture

public struct RootView: View {
    @Bindable var store: StoreOf<RootFeature>
    
    public init(store: StoreOf<RootFeature>) {
        self.store = store
    }
    
    public var body: some View {
        Group {
            if store.isUnlocked {
                DashboardView(store: store)
            } else {
                LockScreenView(store: store)
            }
        }
        .onAppear {
            store.send(.onAppear)
        }
    }
}

import SwiftUI
import ComposableArchitecture

public struct LockScreenView: View {
    @Bindable var store: StoreOf<RootFeature>
    
    public init(store: StoreOf<RootFeature>) {
        self.store = store
    }
    
    public var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            
            VStack(spacing: 8) {
                Text("Proton Health")
                    .font(.largeTitle.bold())
                
                Text("Your data is strictly yours.")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Button {
                store.send(.unlockButtonTapped)
            } label: {
                HStack {
                    Image(systemName: "faceid")
                    Text("Unlock Dashboard")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.purple)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 48)
        }
        .background(Color(.systemBackground))
        .alert($store.scope(state: \.alert, action: \.alert))
    }
}

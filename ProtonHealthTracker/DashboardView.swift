import SwiftUI
import ComposableArchitecture

public struct DashboardView: View {
    @Bindable var store: StoreOf<RootFeature>
    
    @State private var selectedMood: Mood = .good
    @State private var cycleDay: String = ""
    @State private var notes: String = ""
    
    public init(store: StoreOf<RootFeature>) {
        self.store = store
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    privacyManifestBanner
                    
                    logSymptomCard
                    
                    if !store.symptoms.isEmpty {
                        historySection
                    }
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        store.send(.lockApp)
                    } label: {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(.purple)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
        }
    }
    
    private var privacyManifestBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "shield.checkered")
                .font(.system(size: 24))
                .foregroundStyle(.green)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Privacy-First by Design")
                    .font(.headline)
                Text("Zero tracking. Your data is encrypted with Apple CryptoKit and never leaves your device.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
    
    private var logSymptomCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Log Today")
                .font(.title2.bold())
            
            HStack {
                Text("Cycle Day")
                Spacer()
                TextField("e.g. 14", text: $cycleDay)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
            }
            
            Divider()
            
            VStack(alignment: .leading) {
                Text("Mood")
                Picker("Mood", selection: $selectedMood) {
                    ForEach(Mood.allCases) { mood in
                        Text(mood.rawValue).tag(mood)
                    }
                }
                .pickerStyle(.segmented)
            }
            
            Divider()
            
            TextField("Notes (optional)", text: $notes)
            
            Button {
                let day = Int(cycleDay) ?? 0
                store.send(.addSymptom(mood: selectedMood, cycleDay: day, notes: notes))
                
                // Reset fields
                cycleDay = ""
                notes = ""
                selectedMood = .good
            } label: {
                Text("Save Securely")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(.top, 8)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
    
    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Encrypted History")
                .font(.title3.bold())
            
            ForEach(store.symptoms) { symptom in
                HStack {
                    VStack(alignment: .leading) {
                        Text("Day \(symptom.cycleDay)")
                            .font(.headline)
                        Text(symptom.date, style: .date)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(symptom.mood.rawValue)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.purple.opacity(0.1))
                        .foregroundStyle(.purple)
                        .clipShape(Capsule())
                }
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }
}

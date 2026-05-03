import Foundation

public enum Mood: String, CaseIterable, Identifiable, Codable, Equatable {
    case excellent = "Excellent"
    case good = "Good"
    case neutral = "Neutral"
    case poor = "Poor"
    case terrible = "Terrible"
    
    public var id: Self { self }
}

public struct Symptom: Identifiable, Codable, Equatable {
    public let id: UUID
    public let date: Date
    public let mood: Mood
    public let cycleDay: Int
    public let notes: String
    
    public init(id: UUID = UUID(), date: Date = Date(), mood: Mood, cycleDay: Int, notes: String = "") {
        self.id = id
        self.date = date
        self.mood = mood
        self.cycleDay = cycleDay
        self.notes = notes
    }
}

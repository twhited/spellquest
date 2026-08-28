import Foundation

struct SpellingWord: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var text: String
    var timesCorrect: Int = 0
    var timesAttempted: Int = 0

    var isMastered: Bool {
        timesCorrect >= 3
    }
}

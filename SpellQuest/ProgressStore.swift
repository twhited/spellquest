import Foundation
import Combine
import SwiftUI

final class ProgressStore: ObservableObject {
    @Published var words: [SpellingWord] {
        didSet { saveWords() }
    }
    @Published var totalStars: Int {
        didSet { UserDefaults.standard.set(totalStars, forKey: Keys.stars) }
    }
    @Published var bestStreak: Int {
        didSet { UserDefaults.standard.set(bestStreak, forKey: Keys.bestStreak) }
    }

    private enum Keys {
        static let words = "spellquest.words"
        static let stars = "spellquest.totalStars"
        static let bestStreak = "spellquest.bestStreak"
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Keys.words),
           let decoded = try? JSONDecoder().decode([SpellingWord].self, from: data) {
            self.words = decoded
        } else {
            self.words = ProgressStore.starterWords
        }
        self.totalStars = UserDefaults.standard.integer(forKey: Keys.stars)
        self.bestStreak = UserDefaults.standard.integer(forKey: Keys.bestStreak)
    }

    func addWord(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard !words.contains(where: { $0.text.lowercased() == trimmed.lowercased() }) else { return }
        words.append(SpellingWord(text: trimmed.lowercased()))
    }

    func removeWord(at offsets: IndexSet) {
        words.remove(atOffsets: offsets)
    }

    func recordAttempt(for word: SpellingWord, correct: Bool) {
        guard let idx = words.firstIndex(where: { $0.id == word.id }) else { return }
        words[idx].timesAttempted += 1
        if correct {
            words[idx].timesCorrect += 1
        }
    }

    private func saveWords() {
        if let data = try? JSONEncoder().encode(words) {
            UserDefaults.standard.set(data, forKey: Keys.words)
        }
    }

    static let starterWords: [SpellingWord] = [
        "cat", "dog", "sun", "run", "big", "red", "mom", "dad", "yes", "no",
        "the", "and", "see", "play", "jump", "book", "tree", "home", "frog", "star"
    ].map { SpellingWord(text: $0) }
}

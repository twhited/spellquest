import SwiftUI

private enum Feedback {
    case correct, incorrect
}

struct SpellItOutView: View {
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var speech: SpeechManager
    @Environment(\.dismiss) private var dismiss

    @State private var queue: [SpellingWord] = []
    @State private var currentIndex = 0
    @State private var typed = ""
    @State private var feedback: Feedback?
    @State private var hasHeard = false
    @State private var roundStars = 0
    @State private var streak = 0
    @State private var showComplete = false
    @State private var shakeTrigger: CGFloat = 0
    @FocusState private var focused: Bool

    private var currentWord: SpellingWord? {
        queue.indices.contains(currentIndex) ? queue[currentIndex] : nil
    }

    private var borderColor: Color {
        switch feedback {
        case .correct: return Theme.success
        case .incorrect: return .red
        case .none: return .clear
        }
    }

    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            SparkleField()

            if queue.isEmpty {
                Text("Add some words first! 📝")
                    .font(Theme.rounded(20))
                    .foregroundStyle(.white)
            } else if let word = currentWord {
                VStack(spacing: 20) {
                    HStack {
                        Text("Word \(currentIndex + 1)/\(queue.count)")
                            .font(Theme.rounded(14))
                            .foregroundStyle(.white.opacity(0.9))
                        Spacer()
                        if streak > 1 {
                            Text("🔥 \(streak)")
                                .font(Theme.rounded(16))
                                .foregroundStyle(.white)
                        }
                        StarBadge(count: store.totalStars)
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)

                    Spacer()

                    VStack(spacing: 22) {
                        Button {
                            speech.speak(word.text)
                            hasHeard = true
                        } label: {
                            VStack(spacing: 10) {
                                Text("🔊").font(.system(size: 60))
                                Text(hasHeard ? "Hear It Again" : "Press to Hear the Word")
                                    .font(Theme.rounded(18))
                                    .multilineTextAlignment(.center)
                            }
                            .foregroundStyle(.white)
                            .frame(width: 240, height: 160)
                            .background(Theme.accent, in: RoundedRectangle(cornerRadius: 26))
                            .shadow(color: .black.opacity(0.2), radius: 8, y: 6)
                        }
                        .buttonStyle(BouncyButtonStyle())

                        VStack(spacing: 12) {
                            TextField("Type the word...", text: $typed)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .multilineTextAlignment(.center)
                                .font(Theme.rounded(24))
                                .padding()
                                .background(Color(white: 0.98), in: RoundedRectangle(cornerRadius: 18))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(borderColor, lineWidth: 3)
                                )
                                .disabled(!hasHeard || feedback != nil)
                                .focused($focused)
                                .modifier(ShakeEffect(animatableData: shakeTrigger))
                                .onSubmit { checkAnswer() }

                            if !hasHeard {
                                Text("Tap the speaker first!")
                                    .font(Theme.rounded(14))
                                    .foregroundStyle(Theme.accent.opacity(0.8))
                            } else if let feedback {
                                switch feedback {
                                case .correct:
                                    Text("Awesome! ⭐️")
                                        .font(Theme.rounded(18))
                                        .foregroundStyle(Theme.success)
                                case .incorrect:
                                    Text("So close! It's spelled: \(word.text)")
                                        .font(Theme.rounded(16))
                                        .foregroundStyle(.red)
                                }
                            } else {
                                Button("Check") { checkAnswer() }
                                    .font(Theme.rounded(18))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 32)
                                    .padding(.vertical, 12)
                                    .background(Theme.success, in: Capsule())
                                    .disabled(typed.trimmingCharacters(in: .whitespaces).isEmpty)
                            }
                        }
                    }
                    .padding(24)
                    .background(.white.opacity(0.35), in: RoundedRectangle(cornerRadius: 32))
                    .padding(.horizontal, 20)

                    Spacer()
                    Spacer()
                }

                if feedback == .correct {
                    SparkleBurst().allowsHitTesting(false)
                    DancingUnicorns()
                }
            }

            if showComplete {
                RoundCompleteView(starsEarned: roundStars, onPlayAgain: startRound, onHome: { dismiss() })
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { startRound() }
    }

    private func startRound() {
        queue = store.words.shuffled()
        currentIndex = 0
        typed = ""
        feedback = nil
        hasHeard = false
        roundStars = 0
        streak = 0
        showComplete = false
    }

    private func checkAnswer() {
        guard let word = currentWord, feedback == nil else { return }
        let correct = typed.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == word.text.lowercased()
        store.recordAttempt(for: word, correct: correct)
        if correct {
            feedback = .correct
            streak += 1
            roundStars += 1
            store.totalStars += 1
            if streak > store.bestStreak { store.bestStreak = streak }
            Haptics.success()
        } else {
            feedback = .incorrect
            streak = 0
            Haptics.error()
            withAnimation(.linear(duration: 0.45)) { shakeTrigger += 1 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + (correct ? 1.4 : 1.9)) {
            advance()
        }
    }

    private func advance() {
        typed = ""
        feedback = nil
        hasHeard = false
        if currentIndex + 1 < queue.count {
            currentIndex += 1
        } else {
            showComplete = true
        }
    }
}

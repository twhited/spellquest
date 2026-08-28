import SwiftUI

struct SpellChallengeView: View {
    let word: SpellingWord
    var onFinished: (Bool) -> Void = { _ in }

    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var speech: SpeechManager
    @Environment(\.dismiss) private var dismiss
    @StateObject private var listener = SpeechListener()

    @State private var phase: Phase = .speaking
    @State private var fallen = false
    @State private var flying = false
    @State private var rescued = false
    @State private var timeRemaining: Double = 10.0
    @State private var pollTimer: Timer?
    @State private var permissionMessage: String?

    private enum Phase {
        case speaking, listening, success, retry
    }

    var body: some View {
        ZStack {
            skyGradient.ignoresSafeArea()
            SparkleField()

            GeometryReader { geo in
                Text("🦄")
                    .font(.system(size: 90))
                    .position(x: geo.size.width / 2, y: unicornY(in: geo.size.height))
                    .animation(.easeIn(duration: 10.0), value: fallen)
                    .animation(.easeOut(duration: 0.7), value: flying)
                    .animation(.spring(response: 0.45, dampingFraction: 0.55), value: rescued)
            }
            .allowsHitTesting(false)

            VStack {
                Spacer()
                LavaPit()
                    .frame(height: 130)
            }
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)

            VStack {
                HStack {
                    Button {
                        finish(success: false)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    Spacer()
                    if phase == .listening {
                        TimerRing(progress: timeRemaining / 10.0)
                            .frame(width: 44, height: 44)
                    }
                }
                .padding()

                Spacer()

                Text(promptText)
                    .font(Theme.rounded(20))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .shadow(color: .black.opacity(0.25), radius: 4, y: 2)

                if phase == .listening {
                    Text(heardLetters.isEmpty ? "· · ·" : heardLetters)
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .tracking(6)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 12)
                        .background(.white.opacity(0.25), in: RoundedRectangle(cornerRadius: 18))
                        .padding(.top, 14)
                }

                Spacer()
                Spacer()
            }

            if phase == .success {
                SparkleBurst().allowsHitTesting(false)
            }

            if let permissionMessage {
                VStack(spacing: 16) {
                    Text("🎤").font(.system(size: 46))
                    Text(permissionMessage)
                        .font(Theme.rounded(16))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                    Button("OK") { finish(success: false) }
                        .font(Theme.rounded(16))
                        .padding(.horizontal, 28)
                        .padding(.vertical, 10)
                        .background(Theme.accent, in: Capsule())
                        .foregroundStyle(.white)
                }
                .padding(28)
                .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 24))
                .padding(40)
            }
        }
        .onAppear { beginChallenge() }
        .onDisappear { cleanup() }
    }

    private var skyGradient: LinearGradient {
        LinearGradient(
            colors: [Color(red: 0.55, green: 0.35, blue: 0.85), Color(red: 0.95, green: 0.55, blue: 0.35)],
            startPoint: .top, endPoint: .bottom
        )
    }

    private var promptText: String {
        switch phase {
        case .speaking:
            return "Listen carefully..."
        case .listening:
            return "Spell it out loud! 🎤"
        case .success:
            return "You got it! ✨"
        case .retry:
            return "So close! It's spelled: \(word.text)"
        }
    }

    private var heardLetters: String {
        SpeechListener.normalizedLetters(listener.transcript).uppercased()
    }

    private func unicornY(in height: CGFloat) -> CGFloat {
        if flying { return -100 }
        if rescued { return height * 0.50 }
        if fallen { return height * 0.70 }
        return height * 0.20
    }

    private func beginChallenge() {
        phase = .speaking
        fallen = false
        flying = false
        rescued = false
        permissionMessage = nil
        speech.speak(word.text)
        let estimatedDuration = max(0.9, Double(word.text.count) * 0.12 + 0.6)
        DispatchQueue.main.asyncAfter(deadline: .now() + estimatedDuration) {
            requestPermissionAndListen()
        }
    }

    private func requestPermissionAndListen() {
        listener.requestAuthorization { granted in
            if granted {
                startListeningPhase()
            } else {
                permissionMessage = "Ask a grown-up to turn on Microphone and Speech Recognition for SpellQuest in Settings."
            }
        }
    }

    private func startListeningPhase() {
        phase = .listening
        timeRemaining = 10.0
        withAnimation(.easeIn(duration: 10.0)) {
            fallen = true
        }
        listener.startListening()

        let deadline = Date().addingTimeInterval(10.0)
        pollTimer?.invalidate()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            if let error = listener.lastError {
                timer.invalidate()
                listener.stopListening()
                permissionMessage = error
                return
            }

            let remaining = deadline.timeIntervalSinceNow
            timeRemaining = max(0, remaining)

            let letters = SpeechListener.normalizedLetters(listener.transcript)
            let target = SpeechListener.normalizedLetters(word.text)
            let isMatch = SpellChallengeView.fuzzyMatch(target: target, heard: letters)

            if !target.isEmpty && isMatch {
                timer.invalidate()
                handleSuccess()
            } else if remaining <= 0 {
                timer.invalidate()
                handleTimeout()
            }
        }
    }

    private func handleSuccess() {
        listener.stopListening()
        phase = .success
        withAnimation(.easeOut(duration: 0.7)) {
            flying = true
        }
        SoundEffects.shared.playMagicSuccess()
        Haptics.success()
        store.recordAttempt(for: word, correct: true)
        store.totalStars += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            finish(success: true)
        }
    }

    private func handleTimeout() {
        listener.stopListening()
        phase = .retry
        withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) {
            rescued = true
        }
        SoundEffects.shared.playGentleRetry()
        Haptics.error()
        store.recordAttempt(for: word, correct: false)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            finish(success: false)
        }
    }

    /// A generous match for a young child spelling out loud: exact match, the
    /// target appearing as a contiguous run, the target's letters appearing in
    /// order with stray sounds mixed in, or a small number of letter differences
    /// (commonly-confused letter sounds like B/D/E/G/P/T/V/Z count as close).
    static func fuzzyMatch(target: String, heard: String) -> Bool {
        guard !target.isEmpty, !heard.isEmpty else { return false }
        if target.count <= 2 {
            return heard == target
        }
        if heard.contains(target) { return true }
        if isSubsequence(target, in: heard) { return true }
        return editDistance(target, heard) <= max(1, target.count / 3)
    }

    private static func isSubsequence(_ target: String, in text: String) -> Bool {
        var ti = target.startIndex
        for ch in text {
            if ch == target[ti] {
                ti = target.index(after: ti)
                if ti == target.endIndex { return true }
            }
        }
        return false
    }

    private static func editDistance(_ a: String, _ b: String) -> Int {
        let a = Array(a), b = Array(b)
        var prev = Array(0...b.count)
        var curr = [Int](repeating: 0, count: b.count + 1)
        for i in 1...max(a.count, 1) where a.count > 0 {
            curr[0] = i
            for j in 1...max(b.count, 1) where b.count > 0 {
                if a[i - 1] == b[j - 1] {
                    curr[j] = prev[j - 1]
                } else {
                    curr[j] = 1 + min(prev[j - 1], prev[j], curr[j - 1])
                }
            }
            prev = curr
        }
        return b.isEmpty ? a.count : prev[b.count]
    }

    private func finish(success: Bool) {
        cleanup()
        onFinished(success)
        dismiss()
    }

    private func cleanup() {
        pollTimer?.invalidate()
        pollTimer = nil
        listener.stopListening()
    }
}

struct TimerRing: View {
    var progress: Double

    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.3), lineWidth: 5)
            Circle()
                .trim(from: 0, to: max(0, min(1, progress)))
                .stroke(Color.white, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

struct LavaPit: View {
    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(
                colors: [Color(red: 1.0, green: 0.55, blue: 0.15), Color(red: 0.82, green: 0.14, blue: 0.05)],
                startPoint: .top, endPoint: .bottom
            )
            HStack(spacing: 20) {
                ForEach(0..<6, id: \.self) { i in
                    Circle()
                        .fill(Color.yellow.opacity(0.55))
                        .frame(width: 12 + CGFloat(i % 3) * 4)
                        .offset(y: i % 2 == 0 ? -4 : 4)
                }
            }
            .padding(.top, 14)
        }
        .clipShape(WavyTop())
    }
}

struct WavyTop: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let waveHeight: CGFloat = 14
        let waves = 6
        let stepX = rect.width / CGFloat(waves)
        path.move(to: CGPoint(x: 0, y: waveHeight))
        for i in 0..<waves {
            let x1 = stepX * CGFloat(i) + stepX / 2
            let x2 = stepX * CGFloat(i + 1)
            path.addQuadCurve(to: CGPoint(x: x2, y: waveHeight), control: CGPoint(x: x1, y: 0))
        }
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        return path
    }
}

import SwiftUI

struct ListenExploreView: View {
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var speech: SpeechManager
    @State private var bouncingID: UUID?
    @State private var activeWord: SpellingWord?

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 14)]

    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            SparkleField()

            VStack {
                Text("🎧 Tap a Word to Try It")
                    .font(Theme.rounded(20))
                    .foregroundStyle(.white)
                    .padding(.top, 12)

                if store.words.isEmpty {
                    Spacer()
                    Text("Add some words first!")
                        .font(Theme.rounded(18))
                        .foregroundStyle(.white)
                    Spacer()
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(store.words) { word in
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
                                        bouncingID = word.id
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                        bouncingID = nil
                                    }
                                    activeWord = word
                                } label: {
                                    VStack(spacing: 6) {
                                        Text("🔊").font(.system(size: 26))
                                        Text(word.text.capitalized)
                                            .font(Theme.rounded(18))
                                        HStack(spacing: 4) {
                                            Image(systemName: "checkmark.seal.fill")
                                                .font(.system(size: 12))
                                            Text("\(word.timesCorrect)\(word.isMastered ? " 👑" : "")")
                                                .font(Theme.rounded(13))
                                        }
                                        .foregroundStyle(Theme.success)
                                        .padding(.top, 2)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 18)
                                    .background(Theme.cardGradient, in: RoundedRectangle(cornerRadius: 20))
                                    .foregroundStyle(Theme.accent)
                                    .scaleEffect(bouncingID == word.id ? 1.1 : 1.0)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $activeWord) { word in
            SpellChallengeView(word: word)
        }
    }
}

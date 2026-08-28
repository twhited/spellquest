import SwiftUI

struct WordManagerView: View {
    @EnvironmentObject var store: ProgressStore
    @State private var newWord: String = ""

    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            SparkleField()
            VStack(spacing: 16) {
                Text("Her Spelling Words")
                    .font(Theme.rounded(24))
                    .foregroundStyle(.white)
                    .padding(.top, 12)

                HStack {
                    TextField("Add a new word", text: $newWord)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(12)
                        .background(.white, in: RoundedRectangle(cornerRadius: 14))
                        .onSubmit {
                            store.addWord(newWord)
                            newWord = ""
                        }
                    Button {
                        store.addWord(newWord)
                        newWord = ""
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 34))
                            .foregroundStyle(Theme.success)
                    }
                }
                .padding(.horizontal)

                if store.words.isEmpty {
                    Spacer()
                    Text("No words yet — add one above!")
                        .font(Theme.rounded(16))
                        .foregroundStyle(.white)
                    Spacer()
                } else {
                    List {
                        ForEach(store.words) { word in
                            HStack {
                                Text(word.text.capitalized)
                                    .font(Theme.rounded(18))
                                Spacer()
                                if word.isMastered {
                                    Text("👑").font(.system(size: 18))
                                }
                            }
                            .listRowBackground(Color.white.opacity(0.85))
                        }
                        .onDelete(perform: store.removeWord)
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.plain)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }
}

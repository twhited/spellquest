import SwiftUI

struct RoundCompleteView: View {
    let starsEarned: Int
    var onPlayAgain: () -> Void
    var onHome: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 20) {
                Text("🎉👑🦄🎉").font(.system(size: 46))
                Text("Level Complete!")
                    .font(Theme.rounded(28))
                Text("You earned \(starsEarned) ⭐️")
                    .font(Theme.rounded(20))
                HStack(spacing: 16) {
                    Button(action: onPlayAgain) {
                        Text("Play Again")
                            .font(Theme.rounded(17))
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Theme.success, in: RoundedRectangle(cornerRadius: 16))
                            .foregroundStyle(.white)
                    }
                    Button(action: onHome) {
                        Text("Home")
                            .font(Theme.rounded(17))
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16))
                            .foregroundStyle(.white)
                    }
                }
            }
            .padding(28)
            .background(.white, in: RoundedRectangle(cornerRadius: 28))
            .padding(32)
            .overlay(SparkleBurst().allowsHitTesting(false))
        }
    }
}

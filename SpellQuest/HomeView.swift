import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: ProgressStore

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()
                SparkleField()
                VStack(spacing: 26) {
                    HStack {
                        Spacer()
                        StarBadge(count: store.totalStars)
                            .padding(.trailing)
                    }
                    .padding(.top, 8)

                    Spacer()

                    Text("👑🦄")
                        .font(.system(size: 68))

                    Text("Spelling Quest")
                        .font(Theme.rounded(36))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.15), radius: 3, y: 2)

                    if store.bestStreak > 1 {
                        Text("🔥 Best streak: \(store.bestStreak)")
                            .font(Theme.rounded(16))
                            .foregroundStyle(.white.opacity(0.9))
                    }

                    VStack(spacing: 16) {
                        NavigationLink {
                            ListenExploreView()
                        } label: {
                            MenuButtonLabel(title: "Listen & Explore", icon: "🎧", color: Theme.accent)
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            SpellItOutView()
                        } label: {
                            MenuButtonLabel(title: "Spell It Out!", icon: "🪄", color: Theme.success)
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            WordManagerView()
                        } label: {
                            MenuButtonLabel(title: "Manage Words", icon: "📝", color: .white.opacity(0.9), textColor: Theme.accent)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 26)

                    Spacer()
                    Spacer()
                }
            }
        }
    }
}

struct MenuButtonLabel: View {
    var title: String
    var icon: String
    var color: Color
    var textColor: Color = .white

    var body: some View {
        HStack {
            Text(icon).font(.system(size: 26))
            Text(title).font(Theme.rounded(20))
            Spacer()
            Image(systemName: "chevron.right")
        }
        .foregroundStyle(textColor)
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background(color, in: RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(0.12), radius: 6, y: 4)
    }
}

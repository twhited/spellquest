import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum Theme {
    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 1.0, green: 0.75, blue: 0.9),
            Color(red: 0.78, green: 0.7, blue: 1.0),
            Color(red: 0.65, green: 0.9, blue: 1.0)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let cardGradient = LinearGradient(
        colors: [
            Color(red: 1.0, green: 0.88, blue: 0.96),
            Color(red: 0.92, green: 0.88, blue: 1.0)
        ],
        startPoint: .top, endPoint: .bottom
    )

    static let accent = Color(red: 0.85, green: 0.35, blue: 0.75)
    static let success = Color(red: 0.3, green: 0.78, blue: 0.53)
    static let gold = Color(red: 1.0, green: 0.8, blue: 0.2)

    static func rounded(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

struct BouncyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: configuration.isPressed)
    }
}

struct StarBadge: View {
    var count: Int
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill").foregroundStyle(Theme.gold)
            Text("\(count)").font(Theme.rounded(16))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.white.opacity(0.75), in: Capsule())
    }
}

struct SparkleBurst: View {
    @State private var animate = false
    private let emojis = ["✨", "⭐️", "🌟", "💖", "👑"]

    var body: some View {
        ZStack {
            ForEach(0..<16, id: \.self) { i in
                Text(emojis[i % emojis.count])
                    .font(.system(size: CGFloat.random(in: 18...30)))
                    .offset(
                        x: animate ? CGFloat.random(in: -150...150) : 0,
                        y: animate ? CGFloat.random(in: -170...170) : 0
                    )
                    .opacity(animate ? 0 : 1)
                    .scaleEffect(animate ? 1.2 : 0.3)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.9)) {
                animate = true
            }
        }
    }
}

struct ShakeEffect: GeometryEffect {
    var travelDistance: CGFloat = 10
    var shakesPerUnit: CGFloat = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = travelDistance * sin(animatableData * .pi * shakesPerUnit)
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}

enum Haptics {
    static func success() {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }
    static func error() {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        #endif
    }
}

struct SparkleField: View {
    private struct Spark {
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let opacity: Double
        let symbol: String
    }

    private let sparks: [Spark] = [
        Spark(x: 0.08, y: 0.10, size: 22, opacity: 0.55, symbol: "✨"),
        Spark(x: 0.85, y: 0.08, size: 18, opacity: 0.45, symbol: "⭐️"),
        Spark(x: 0.92, y: 0.35, size: 16, opacity: 0.40, symbol: "✨"),
        Spark(x: 0.06, y: 0.44, size: 20, opacity: 0.40, symbol: "🌟"),
        Spark(x: 0.15, y: 0.90, size: 24, opacity: 0.50, symbol: "✨"),
        Spark(x: 0.80, y: 0.92, size: 20, opacity: 0.45, symbol: "⭐️"),
        Spark(x: 0.50, y: 0.05, size: 16, opacity: 0.35, symbol: "✨"),
        Spark(x: 0.94, y: 0.65, size: 18, opacity: 0.40, symbol: "🌟"),
        Spark(x: 0.10, y: 0.66, size: 14, opacity: 0.35, symbol: "⭐️"),
    ]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<sparks.count, id: \.self) { i in
                    let s = sparks[i]
                    Text(s.symbol)
                        .font(.system(size: s.size))
                        .opacity(s.opacity)
                        .position(x: geo.size.width * s.x, y: geo.size.height * s.y)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct DancingUnicorns: View {
    @State private var flyAcross = false
    @State private var bob = false
    private let rows: [CGFloat] = [0.22, 0.42, 0.62, 0.80]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<rows.count, id: \.self) { i in
                    Text("🦄")
                        .font(.system(size: 44))
                        .rotationEffect(.degrees(bob ? 12 : -12))
                        .offset(y: bob ? -10 : 10)
                        .position(
                            x: flyAcross ? geo.size.width + 60 : -60,
                            y: geo.size.height * rows[i]
                        )
                        .animation(
                            .easeInOut(duration: 1.3).delay(Double(i) * 0.12),
                            value: flyAcross
                        )
                        .animation(
                            .easeInOut(duration: 0.22).repeatCount(8, autoreverses: true).delay(Double(i) * 0.05),
                            value: bob
                        )
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            flyAcross = true
            bob = true
        }
    }
}

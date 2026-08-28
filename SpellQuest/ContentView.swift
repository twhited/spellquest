import SwiftUI

struct ContentView: View {
    @StateObject private var store = ProgressStore()
    @StateObject private var speech = SpeechManager()

    var body: some View {
        HomeView()
            .environmentObject(store)
            .environmentObject(speech)
    }
}

#Preview {
    ContentView()
}

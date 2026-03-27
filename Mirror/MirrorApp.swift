import SwiftUI

@main
struct MirrorApp: App {
    @StateObject var store = MirrorStore()
    @State private var showSplash = true

    // Fonts must register before any view renders — do it in init
    init() {
        FontLoader.registerAll()
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .environmentObject(store)
                    .onAppear { store.load() }

                if showSplash {
                    SplashView()
                        .transition(.opacity)
                        .preferredColorScheme(.light)
                }
            }
            .preferredColorScheme(.light)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                    withAnimation(.easeInOut(duration: 0.9)) {
                        showSplash = false
                    }
                }
            }
        }
    }
}

import SwiftUI

// MARK: — Splash / Loading View
// Cycles through brand illustrations on a navy background, then fades out.
struct SplashView: View {
    private let illustrations = ["IlluHeart", "IlluComposite", "IlluGrowth"]
    @State private var opacities: [Double] = [1, 0, 0]
    @State private var logoAppeared = false

    var body: some View {
        ZStack {
            MirrorTheme.Colors.navy.ignoresSafeArea()

            // Illustration stack — crossfade between them
            ZStack {
                ForEach(illustrations.indices, id: \.self) { i in
                    Image(illustrations[i])
                        .resizable()
                        .scaledToFit()
                        .frame(width: 160, height: 160)
                        .opacity(opacities[i])
                }
            }

            // Mirror wordmark pinned to bottom
            VStack {
                Spacer()
                Image("MirrorLogoDark")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 36)
                    .opacity(logoAppeared ? 1 : 0)
                    .animation(.easeIn(duration: 0.35).delay(0.1), value: logoAppeared)
                    .padding(.bottom, 52)
            }
        }
        .onAppear {
            logoAppeared = true
            // Cycle: 0 → 1 at 0.5s, 1 → 2 at 1.0s
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeInOut(duration: 0.25)) {
                    opacities[0] = 0; opacities[1] = 1
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation(.easeInOut(duration: 0.25)) {
                    opacities[1] = 0; opacities[2] = 1
                }
            }
        }
    }
}

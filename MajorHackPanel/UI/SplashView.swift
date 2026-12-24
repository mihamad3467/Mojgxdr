import SwiftUI

struct SplashView: View {
    @EnvironmentObject var store: AppStore
    @State private var progress: CGFloat = 0.1

    var body: some View {
        ZStack {
            store.activeTheme.background.ignoresSafeArea()
            RadialGradient(
                colors: [store.activeTheme.accent.opacity(0.28), .clear],
                center: .top,
                startRadius: 20,
                endRadius: 340
            ).ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer()
                CrownBrandMark(size: 74)
                Text("MAJOR")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundColor(store.activeTheme.text)
                Text("HACK PANEL")
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                    .foregroundColor(store.activeTheme.accent)
                    .tracking(4)
                Text("More Than Just an App...")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                Spacer()
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.12)).frame(height: 6)
                    Capsule().fill(store.activeTheme.accent).frame(width: 220 * progress, height: 6)
                }
                .frame(width: 220)
                Text("Initializing modules...")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 36)
            }
            .padding()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0)) { progress = 1.0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.15) {
                withAnimation(.easeOut(duration: 0.3)) {
                    store.showSplash = false
                }
            }
        }
    }
}

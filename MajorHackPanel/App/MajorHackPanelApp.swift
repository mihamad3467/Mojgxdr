import SwiftUI

@main
struct MajorHackPanelApp: App {
    @StateObject private var store = AppStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ZStack {
                if store.showSplash {
                    SplashView()
                } else {
                    RootTabView()
                }
                if scenePhase != .active && store.isTweakEnabled("privacy_blur") {
                    Color.black.ignoresSafeArea()
                        .overlay(CrownBrandMark(size: 54))
                }
            }
            .environmentObject(store)
        }
    }
}

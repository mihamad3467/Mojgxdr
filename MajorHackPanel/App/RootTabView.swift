import SwiftUI

struct RootTabView: View {
    @EnvironmentObject var store: AppStore
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem { Label("الرئيسية", systemImage: "house.fill") }
                .tag(0)
            AgentsView()
                .tabItem { Label("AI Agents", systemImage: "brain.head.profile") }
                .tag(1)
            ThemesView()
                .tabItem { Label("Themes", systemImage: "paintpalette.fill") }
                .tag(2)
            FileLabView()
                .tabItem { Label("File Lab", systemImage: "folder.fill") }
                .tag(3)
            NavigationStack { SettingsView() }
                .tabItem { Label("الإعدادات", systemImage: "gearshape.fill") }
                .tag(4)
        }
        .tint(store.activeTheme.accent)
        .preferredColorScheme(store.isTweakEnabled("dark_override") ? .dark : nil)
    }
}

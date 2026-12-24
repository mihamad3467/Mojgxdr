import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: AppStore
    @Binding var selectedTab: Int

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 8) {
                                CrownBrandMark(size: 22)
                                Text("MAJOR HACK PANEL")
                                    .font(.headline.weight(.black))
                                    .foregroundColor(store.activeTheme.text)
                            }
                            Text("الثيم الحالي: \(store.activeTheme.name)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Circle()
                            .fill(store.apiKeyConfigured ? Color.green : Color.orange)
                            .frame(width: 10, height: 10)
                        Text(store.apiKeyConfigured ? "API متصل" : "بدون مفتاح")
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(.secondary)
                    }

                    GlassCard {
                        HStack(spacing: 12) {
                            Image(systemName: "cpu.fill")
                                .font(.system(size: 30))
                                .foregroundColor(store.activeTheme.accent)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("\(store.agents.count) وكيل ذكاء اصطناعي")
                                    .font(.headline.weight(.bold))
                                    .foregroundColor(store.activeTheme.text)
                                Text("تكامل مباشر مع Google Gemini API (نموذج مستقل لكل وكيل)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                    }
                    .onTapGesture { store.haptic(); selectedTab = 1 }

                    HStack(spacing: 10) {
                        MetricPill(icon: "paintpalette.fill", value: "\(store.themes.count)", label: "ثيم")
                        MetricPill(icon: "slider.horizontal.3", value: "\(store.tweaks.filter { $0.isEnabled }.count)", label: "تعديل فعّال")
                        MetricPill(icon: "puzzlepiece.fill", value: "\(store.plugins.count)", label: "إضافة")
                    }

                    Text("الأقسام الرئيسية")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 4)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        quickCard("AI Agents", "brain.head.profile") { selectedTab = 1 }
                        quickCard("Themes", "paintpalette.fill") { selectedTab = 2 }
                        quickCard("File Lab", "folder.fill") { selectedTab = 3 }
                        NavigationLink { TweaksView() } label: { quickLabel("Tweaks", "switch.2") }
                        NavigationLink { AppCustomizerView() } label: { quickLabel("Customizer", "square.grid.2x2.fill") }
                        NavigationLink { SystemStyleLabView() } label: { quickLabel("System Lab", "iphone.gen3") }
                        NavigationLink { RepositoriesView() } label: { quickLabel("Repos", "externaldrive.fill") }
                        NavigationLink { PluginsView() } label: { quickLabel("Plugins", "puzzlepiece.extension.fill") }
                        NavigationLink { AutomationView() } label: { quickLabel("Automation", "bolt.fill") }
                        NavigationLink { BackupView() } label: { quickLabel("Backup", "arrow.triangle.2.circlepath") }
                        NavigationLink { SettingsView() } label: { quickLabel("Settings", "gearshape.fill") }
                    }
                }
                .padding()
            }
            .background(store.activeTheme.background.ignoresSafeArea())
            .navigationBarHidden(true)
        }
    }

    private func quickLabel(_ title: String, _ icon: String) -> some View {
        GlassCard {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(store.activeTheme.accent)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(store.activeTheme.text)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 54)
        }
    }

    private func quickCard(_ title: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Button {
            store.haptic()
            action()
        } label: {
            quickLabel(title, icon)
        }
        .buttonStyle(.plain)
    }
}

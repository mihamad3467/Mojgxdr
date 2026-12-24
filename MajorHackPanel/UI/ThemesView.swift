import SwiftUI

struct ThemesView: View {
    @EnvironmentObject var store: AppStore
    @State private var filter = "الكل"
    @State private var showCreate = false
    @State private var exportText = ""
    @State private var showExport = false

    let filters = ["الكل", "مفضلة", "Cyberpunk", "Minimal", "Anime", "Hacker"]

    var shown: [MajorTheme] {
        switch filter {
        case "الكل": return store.themes
        case "مفضلة": return store.themes.filter { $0.isFavorite }
        default: return store.themes.filter { $0.category == filter }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(filters, id: \.self) { f in
                                Button(f) { filter = f; store.haptic() }
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 14).padding(.vertical, 8)
                                    .background(filter == f ? store.activeTheme.accent : store.activeTheme.surface)
                                    .foregroundColor(filter == f ? .black : store.activeTheme.text)
                                    .clipShape(Capsule())
                            }
                        }
                    }

                    ForEach(shown) { t in
                        GlassCard {
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(LinearGradient(colors: [t.background, t.accent], startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .frame(width: 56, height: 56)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(t.name).font(.headline).foregroundColor(store.activeTheme.text)
                                    Text(t.subtitle).font(.caption).foregroundColor(.secondary)
                                    Text("v\(t.version) • \(t.category)").font(.caption2).foregroundColor(t.accent)
                                }
                                Spacer()
                                Button {
                                    if let idx = store.themes.firstIndex(where: { $0.id == t.id }) {
                                        store.themes[idx].isFavorite.toggle()
                                        store.persist()
                                    }
                                } label: {
                                    Image(systemName: t.isFavorite ? "heart.fill" : "heart")
                                        .foregroundColor(t.isFavorite ? store.activeTheme.accent : .secondary)
                                }
                                Button(store.activeThemeID == t.id ? "مطبق" : "تطبيق") {
                                    store.activeThemeID = t.id
                                    store.persist()
                                    store.haptic(.medium)
                                    store.log("تم تطبيق ثيم: \(t.name)")
                                }
                                .font(.caption.weight(.bold))
                                .padding(.horizontal, 12).padding(.vertical, 7)
                                .background(store.activeThemeID == t.id ? Color.green.opacity(0.25) : store.activeTheme.accent)
                                .foregroundColor(store.activeThemeID == t.id ? .green : .black)
                                .clipShape(Capsule())
                            }
                        }
                    }

                    Button("تصدير جميع الثيمات (JSON)") {
                        if let d = try? JSONEncoder().encode(store.themes), let s = String(data: d, encoding: .utf8) {
                            exportText = s
                            showExport = true
                        }
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundColor(store.activeTheme.accent)
                }
                .padding()
            }
            .background(store.activeTheme.background.ignoresSafeArea())
            .navigationTitle("Themes")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showCreate = true } label: { Image(systemName: "plus.circle.fill") }
                }
            }
            .sheet(isPresented: $showCreate) { CreateThemeSheet() }
            .sheet(isPresented: $showExport) {
                NavigationStack {
                    ScrollView { Text(exportText).font(.caption2.monospaced()).padding().textSelection(.enabled) }
                        .navigationTitle("Theme JSON Export")
                }
            }
        }
    }
}

struct CreateThemeSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var bg = "#06060A"
    @State private var accent = "#FF1744"

    var body: some View {
        NavigationStack {
            Form {
                TextField("اسم الثيم", text: $name)
                TextField("لون الخلفية HEX", text: $bg)
                TextField("لون النيون HEX", text: $accent)
            }
            .navigationTitle("ثيم جديد")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("حفظ") {
                        let t = MajorTheme(
                            id: "custom_\(Int(Date().timeIntervalSince1970))",
                            name: name.isEmpty ? "Custom Theme" : name,
                            subtitle: "ثيم مخصص من المستخدم",
                            category: "Custom",
                            version: "1.0.0",
                            backgroundHex: bg,
                            surfaceHex: "#15151C",
                            accentHex: accent,
                            secondaryAccentHex: accent,
                            textHex: "#FFFFFF",
                            isFavorite: true,
                            isBuiltIn: false
                        )
                        store.themes.insert(t, at: 0)
                        store.activeThemeID = t.id
                        store.persist()
                        dismiss()
                    }
                }
            }
        }
    }
}

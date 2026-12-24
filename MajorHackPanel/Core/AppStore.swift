import SwiftUI
import UIKit

public struct BackupEnvelope: Codable {
    public let schemaVersion: Int
    public let createdAt: Date
    public let activeThemeID: String
    public let themes: [MajorTheme]
    public let agents: [AgentConfig]
    public let tweaks: [MajorTweak]
    public let plugins: [MajorPlugin]
    public let repos: [MajorRepo]
}

public struct LauncherShortcut: Identifiable, Codable, Equatable {
    public var id: UUID = UUID()
    public var name: String
    public var urlScheme: String
    public var group: String
    public var icon: String
    public var isFavorite: Bool
}

@MainActor
public final class AppStore: ObservableObject {
    @Published public var showSplash = true
    @Published public var activeThemeID: String
    @Published public var themes: [MajorTheme]
    @Published public var agents: [AgentConfig]
    @Published public var agentHistories: [String: [AgentMessage]]
    @Published public var tweaks: [MajorTweak]
    @Published public var plugins: [MajorPlugin]
    @Published public var repos: [MajorRepo]
    @Published public var shortcuts: [LauncherShortcut]
    @Published public var actionLog: [String]
    @Published public var apiKeyConfigured: Bool = false

    private let ud = UserDefaults.standard
    public let gemini = GeminiAPIClient()
    public let apiKeyAccount = "google_gemini_api_key"
    public let devTelegramURL = "https://t.me/Maj_ors0"

    public var activeTheme: MajorTheme {
        themes.first(where: { $0.id == activeThemeID }) ?? MajorTheme.presets[0]
    }

    public init() {
        self.activeThemeID = ud.string(forKey: "mhp_active_theme") ?? "cyber_red"
        self.themes = Self.load("mhp_themes", default: MajorTheme.presets)
        self.agents = Self.load("mhp_agents", default: AgentRegistry.allDefaults)
        self.agentHistories = Self.load("mhp_histories", default: [:])
        self.tweaks = Self.load("mhp_tweaks", default: TweaksCatalog.defaults)
        self.plugins = Self.load("mhp_plugins", default: [])
        self.repos = Self.load("mhp_repos", default: [])
        self.shortcuts = Self.load("mhp_shortcuts", default: [
            LauncherShortcut(name: "الاختصارات", urlScheme: "shortcuts://", group: "النظام", icon: "bolt.fill", isFavorite: true),
            LauncherShortcut(name: "الإعدادات", urlScheme: "App-Prefs:", group: "النظام", icon: "gearshape.fill", isFavorite: false),
            LauncherShortcut(name: "تلغرام المطور", urlScheme: "https://t.me/Maj_ors0", group: "روابط", icon: "paperplane.fill", isFavorite: true)
        ])
        self.actionLog = ud.stringArray(forKey: "mhp_action_log") ?? []
        self.apiKeyConfigured = !(KeychainStore.read(for: apiKeyAccount) ?? "").isEmpty
        applySystemTweaks()
    }

    private static func load<T: Decodable>(_ key: String, default fallback: T) -> T {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode(T.self, from: data) else {
            return fallback
        }
        return decoded
    }

    public func persist() {
        ud.set(activeThemeID, forKey: "mhp_active_theme")
        if let d = try? JSONEncoder().encode(themes) { ud.set(d, forKey: "mhp_themes") }
        if let d = try? JSONEncoder().encode(agents) { ud.set(d, forKey: "mhp_agents") }
        if let d = try? JSONEncoder().encode(agentHistories) { ud.set(d, forKey: "mhp_histories") }
        if let d = try? JSONEncoder().encode(tweaks) { ud.set(d, forKey: "mhp_tweaks") }
        if let d = try? JSONEncoder().encode(plugins) { ud.set(d, forKey: "mhp_plugins") }
        if let d = try? JSONEncoder().encode(repos) { ud.set(d, forKey: "mhp_repos") }
        if let d = try? JSONEncoder().encode(shortcuts) { ud.set(d, forKey: "mhp_shortcuts") }
        ud.set(Array(actionLog.prefix(80)), forKey: "mhp_action_log")
    }

    public func log(_ message: String) {
        let stamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .short)
        actionLog.insert("[\(stamp)] \(message)", at: 0)
        persist()
    }

    public func isTweakEnabled(_ id: String) -> Bool {
        tweaks.first(where: { $0.id == id })?.isEnabled ?? false
    }

    public func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        guard isTweakEnabled("haptics") else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    public func applySystemTweaks() {
        UIApplication.shared.isIdleTimerDisabled = isTweakEnabled("keep_awake")
    }

    public func saveAPIKey(_ key: String) -> Bool {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        let ok = trimmed.isEmpty ? KeychainStore.delete(for: apiKeyAccount) : KeychainStore.save(trimmed, for: apiKeyAccount)
        self.apiKeyConfigured = !(KeychainStore.read(for: apiKeyAccount) ?? "").isEmpty
        log(trimmed.isEmpty ? "تم حذف مفتاح Gemini API من Keychain" : "تم حفظ مفتاح Gemini API بأمان في Keychain")
        return ok
    }

    public func currentAPIKey() -> String {
        KeychainStore.read(for: apiKeyAccount) ?? ""
    }

    public func exportBackupJSON() throws -> String {
        let env = BackupEnvelope(
            schemaVersion: 1,
            createdAt: Date(),
            activeThemeID: activeThemeID,
            themes: themes,
            agents: agents,
            tweaks: tweaks,
            plugins: plugins,
            repos: repos
        )
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        enc.dateEncodingStrategy = .iso8601
        let data = try enc.encode(env)
        return String(data: data, encoding: .utf8) ?? "{}"
    }

    public func restoreBackupJSON(_ json: String) throws {
        guard let data = json.data(using: .utf8) else {
            throw NSError(domain: "Backup", code: 1, userInfo: [NSLocalizedDescriptionKey: "نص JSON غير صالح."])
        }
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        let env = try dec.decode(BackupEnvelope.self, from: data)
        guard env.schemaVersion == 1 else {
            throw NSError(domain: "Backup", code: 2, userInfo: [NSLocalizedDescriptionKey: "إصدار النسخة الاحتياطية غير مدعوم."])
        }
        self.activeThemeID = env.activeThemeID
        self.themes = env.themes
        self.agents = env.agents
        self.tweaks = env.tweaks
        self.plugins = env.plugins
        self.repos = env.repos
        persist()
        applySystemTweaks()
        log("تمت استعادة النسخة الاحتياطية بنجاح")
    }
}

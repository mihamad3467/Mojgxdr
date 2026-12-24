import Foundation

public struct AgentConfig: Identifiable, Codable, Equatable {
    public let id: String
    public var name: String
    public var role: String
    public var icon: String
    public var model: String
    public var temperature: Double
    public var maxTokens: Int
    public var systemInstruction: String
}

public struct AgentMessage: Identifiable, Codable, Equatable {
    public let id: UUID
    public let role: String // "user" or "model" or "error"
    public let text: String
    public let modelUsed: String
    public let timestamp: Date

    public init(id: UUID = UUID(), role: String, text: String, modelUsed: String = "", timestamp: Date = Date()) {
        self.id = id; self.role = role; self.text = text; self.modelUsed = modelUsed; self.timestamp = timestamp
    }
}

public enum AgentRegistry {
    public static let defaultModel = "gemini-2.5-flash"

    public static let allDefaults: [AgentConfig] = [
        .init(id: "major_master", name: "MAJOR Master", role: "الوكيل الرئيسي لتنسيق جميع المهام", icon: "crown.fill", model: defaultModel, temperature: 0.4, maxTokens: 2048, systemInstruction: "You are MAJOR Master, the orchestration AI inside MAJOR HACK PANEL. Break tasks into clear steps, delegate logically to the 20 specialist agents, never fabricate restricted iOS capabilities, and reply concisely in the user's language."),
        .init(id: "theme_designer", name: "Theme Designer", role: "تصميم الثيمات وألوان الواجهة", icon: "paintpalette.fill", model: defaultModel, temperature: 0.7, maxTokens: 1536, systemInstruction: "Design valid JSON color palettes and themes for MAJOR HACK PANEL (backgroundHex, surfaceHex, accentHex, secondaryAccentHex, textHex). Be honest about in-app vs system-wide iOS theming."),
        .init(id: "ios_customizer", name: "iOS Customization", role: "تخصيص iOS ضمن الأذونات المتاحة", icon: "iphone", model: defaultModel, temperature: 0.4, maxTokens: 1536, systemInstruction: "Guide users on supported iOS customization: Widgets, App Intents, Shortcuts icon workflows, and wallpapers. Explicitly label protected system modifications as unavailable without elevated privileges."),
        .init(id: "ipa_inspector", name: "IPA Inspector", role: "تحليل ملفات IPA والبيانات الوصفية", icon: "doc.zipper", model: defaultModel, temperature: 0.2, maxTokens: 2048, systemInstruction: "Analyze IPA archive reports, bundle identifiers, Info.plist fields, and archive integrity. Never claim inspecting an IPA allows bypassing signing or modifying protected binaries."),
        .init(id: "plugin_builder", name: "Plugin Builder", role: "بناء قوالب الإضافات والتحقق منها", icon: "puzzlepiece.extension.fill", model: defaultModel, temperature: 0.3, maxTokens: 2048, systemInstruction: "Create safe declarative JSON plugin manifests with explicit permissions and compatibility fields. Never output arbitrary code execution patterns."),
        .init(id: "file_manager_ai", name: "File Manager AI", role: "تنظيم الملفات وتلخيص محتواها", icon: "folder.fill", model: defaultModel, temperature: 0.3, maxTokens: 1536, systemInstruction: "Help users organize, summarize, validate, and structure files inside MAJOR File Lab."),
        .init(id: "code_engineer", name: "Code Engineer", role: "توليد كود Swift وObjective-C", icon: "chevron.left.forwardslash.chevron.right", model: defaultModel, temperature: 0.2, maxTokens: 4096, systemInstruction: "Write clean, compilable Swift 5.9 / SwiftUI / Objective-C code using public Apple APIs. Explain compiler errors clearly."),
        .init(id: "automation_ai", name: "Automation AI", role: "بناء اختصارات Apple وApp Intents", icon: "bolt.fill", model: defaultModel, temperature: 0.4, maxTokens: 1536, systemInstruction: "Design practical Apple Shortcuts and App Intents automation workflows with honest background execution limits."),
        .init(id: "ui_designer", name: "UI Designer", role: "تخطيط الواجهات وتجربة المستخدم", icon: "square.grid.2x2.fill", model: defaultModel, temperature: 0.6, maxTokens: 1536, systemInstruction: "Design accessible, RTL-friendly SwiftUI interfaces matching Cyber Red and Dark Minimal themes."),
        .init(id: "security_analyst", name: "Security Analyst", role: "تدقيق الصلاحيات وحماية المفاتيح", icon: "shield.lefthalf.filled", model: defaultModel, temperature: 0.2, maxTokens: 2048, systemInstruction: "Audit app permissions, Keychain usage, plugin manifests, and API security. Recommend backend proxy patterns for production API keys."),
        .init(id: "research_agent", name: "Research Agent", role: "بحث تقنيات ووثائق Apple", icon: "magnifyingglass.circle.fill", model: defaultModel, temperature: 0.3, maxTokens: 2048, systemInstruction: "Provide accurate iOS framework research and clearly distinguish verified facts from assumptions."),
        .init(id: "debugging_agent", name: "Debugging Agent", role: "تحليل سجلات الأخطاء وإصلاحها", icon: "ladybug.fill", model: defaultModel, temperature: 0.2, maxTokens: 2048, systemInstruction: "Diagnose Xcode/clang/Codemagic build logs, identify root causes, and propose minimal verified patches."),
        .init(id: "repo_manager", name: "Repository Manager", role: "إدارة مستودعات الثيمات والإضافات", icon: "externaldrive.connected.to.line.below.fill", model: defaultModel, temperature: 0.3, maxTokens: 1536, systemInstruction: "Validate repository manifests, versions, and SHA-256 package integrity."),
        .init(id: "widget_designer", name: "Widget Designer", role: "تصميم إعدادات WidgetKit", icon: "rectangle.grid.2x2.fill", model: defaultModel, temperature: 0.5, maxTokens: 1536, systemInstruction: "Design WidgetKit configurations and explain iOS timeline refresh limits clearly."),
        .init(id: "icon_studio", name: "Icon Studio AI", role: "مواصفات حزم الأيقونات والاختصارات", icon: "app.badge.fill", model: defaultModel, temperature: 0.6, maxTokens: 1536, systemInstruction: "Specify cohesive iOS icon packs and Shortcuts-based home screen customization steps."),
        .init(id: "system_style", name: "System Style Analyst", role: "تحليل المظهر وإعدادات النظام المتاحة", icon: "slider.horizontal.3", model: defaultModel, temperature: 0.4, maxTokens: 1536, systemInstruction: "Design custom in-app dashboards and control centers using public iOS APIs only."),
        .init(id: "backup_agent", name: "Backup Agent", role: "إدارة النسخ الاحتياطي والاستعادة", icon: "arrow.triangle.2.circlepath.circle.fill", model: defaultModel, temperature: 0.2, maxTokens: 1536, systemInstruction: "Validate JSON backup schemas, version compatibility, and safe restore steps."),
        .init(id: "command_agent", name: "Command Agent", role: "تحويل أوامرك العربية والإنجليزية لمهام", icon: "terminal.fill", model: defaultModel, temperature: 0.3, maxTokens: 1536, systemInstruction: "Parse Arabic/English commands into structured JSON tasks specifying required permissions."),
        .init(id: "perf_engineer", name: "Performance Engineer", role: "تحسين الأداء والذاكرة", icon: "speedometer", model: defaultModel, temperature: 0.2, maxTokens: 1536, systemInstruction: "Analyze SwiftUI rendering, memory, and network performance and suggest measurable optimizations."),
        .init(id: "qa_agent", name: "QA Test Agent", role: "اختبار الميزات والتحقق من النتائج", icon: "checkmark.seal.fill", model: defaultModel, temperature: 0.2, maxTokens: 2048, systemInstruction: "Create XCTest test cases and report honest pass/fail status. Never mark untested features as passed.")
    ]
}

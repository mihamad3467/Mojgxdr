import SwiftUI

public struct MajorTheme: Identifiable, Codable, Equatable {
    public var id: String
    public var name: String
    public var subtitle: String
    public var category: String
    public var version: String
    public var backgroundHex: String
    public var surfaceHex: String
    public var accentHex: String
    public var secondaryAccentHex: String
    public var textHex: String
    public var isFavorite: Bool
    public var isBuiltIn: Bool

    public var background: Color { Color(hex: backgroundHex) }
    public var surface: Color { Color(hex: surfaceHex) }
    public var accent: Color { Color(hex: accentHex) }
    public var secondaryAccent: Color { Color(hex: secondaryAccentHex) }
    public var text: Color { Color(hex: textHex) }

    public static let presets: [MajorTheme] = [
        MajorTheme(id: "cyber_red", name: "Cyber Red", subtitle: "ثيم سايبربانك نيون أحمر", category: "Cyberpunk", version: "1.0.0", backgroundHex: "#06060A", surfaceHex: "#121018", accentHex: "#FF1744", secondaryAccentHex: "#FF5252", textHex: "#F5F7FA", isFavorite: true, isBuiltIn: true),
        MajorTheme(id: "dark_minimal", name: "Dark Minimal", subtitle: "ثيم أسود بسيط وأنيق", category: "Minimal", version: "1.0.0", backgroundHex: "#09090D", surfaceHex: "#15151C", accentHex: "#E5E7EB", secondaryAccentHex: "#9CA3AF", textHex: "#F9FAFB", isFavorite: true, isBuiltIn: true),
        MajorTheme(id: "hacker_matrix", name: "Hacker Core", subtitle: "أسود مع نيون أخضر تقني", category: "Hacker", version: "1.0.0", backgroundHex: "#050A07", surfaceHex: "#0D1711", accentHex: "#00E676", secondaryAccentHex: "#69F0AE", textHex: "#E8F5E9", isFavorite: false, isBuiltIn: true),
        MajorTheme(id: "neon_blue", name: "Neon Blue", subtitle: "أزرق كهربائي مستقبلي", category: "Blue & Black", version: "1.0.0", backgroundHex: "#050814", surfaceHex: "#0E162B", accentHex: "#00B0FF", secondaryAccentHex: "#40C4FF", textHex: "#E3F2FD", isFavorite: false, isBuiltIn: true),
        MajorTheme(id: "anime_dark", name: "Anime Dark", subtitle: "بنفسجي قاتم بطابع أنمي", category: "Anime", version: "1.0.0", backgroundHex: "#090612", surfaceHex: "#171026", accentHex: "#C026D3", secondaryAccentHex: "#E879F9", textHex: "#FAF5FF", isFavorite: false, isBuiltIn: true),
        MajorTheme(id: "gothic_crimson", name: "Gothic Blood", subtitle: "قوطي داكن مع قرمزي عميق", category: "Gothic", version: "1.0.0", backgroundHex: "#080506", surfaceHex: "#160D10", accentHex: "#D50000", secondaryAccentHex: "#8C1D2C", textHex: "#F3E5E5", isFavorite: false, isBuiltIn: true),
        MajorTheme(id: "glass_black", name: "Glass Black", subtitle: "زجاجي شفاف بلمسة فضية", category: "Glassmorphism", version: "1.0.0", backgroundHex: "#07090D", surfaceHex: "#141A24", accentHex: "#94A3B8", secondaryAccentHex: "#CBD5E1", textHex: "#F8FAFC", isFavorite: false, isBuiltIn: true),
        MajorTheme(id: "royal_black", name: "Royal Black", subtitle: "ملكي أسود وذهبي فاخر", category: "Futuristic", version: "1.0.0", backgroundHex: "#080705", surfaceHex: "#17140E", accentHex: "#F59E0B", secondaryAccentHex: "#FCD34D", textHex: "#FFFBEB", isFavorite: false, isBuiltIn: true),
        MajorTheme(id: "moonlight", name: "Moonlight", subtitle: "رمادي قمري هادئ", category: "Minimal", version: "1.0.0", backgroundHex: "#0B0F14", surfaceHex: "#161E29", accentHex: "#7DD3FC", secondaryAccentHex: "#BAE6FD", textHex: "#F0F9FF", isFavorite: false, isBuiltIn: true),
        MajorTheme(id: "neon_cyan", name: "Ice Cyan", subtitle: "سماوي نيون حاد", category: "Neon", version: "1.0.0", backgroundHex: "#040A0E", surfaceHex: "#0C1820", accentHex: "#00E5FF", secondaryAccentHex: "#84FFFF", textHex: "#E0F7FA", isFavorite: false, isBuiltIn: true),
        MajorTheme(id: "futuristic_amber", name: "Amber Grid", subtitle: "شبكة مستقبلية كهرمانية", category: "Futuristic", version: "1.0.0", backgroundHex: "#0A0704", surfaceHex: "#1A120A", accentHex: "#FF9100", secondaryAccentHex: "#FFAB40", textHex: "#FFF3E0", isFavorite: false, isBuiltIn: true),
        MajorTheme(id: "red_obsidian", name: "Red Obsidian", subtitle: "أوبسيديان وأحمر ناري", category: "Red & Black", version: "1.0.0", backgroundHex: "#050507", surfaceHex: "#140B0E", accentHex: "#FF2E63", secondaryAccentHex: "#FF6B81", textHex: "#FFFFFF", isFavorite: false, isBuiltIn: true)
    ]
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: Double
        if cleaned.count == 6 {
            r = Double((int >> 16) & 0xFF) / 255.0
            g = Double((int >> 8) & 0xFF) / 255.0
            b = Double(int & 0xFF) / 255.0
        } else {
            r = 1; g = 0.09; b = 0.27
        }
        self.init(red: r, green: g, blue: b)
    }
}

import Foundation

public struct MajorPlugin: Identifiable, Codable, Equatable {
    public var id: String
    public var name: String
    public var version: String
    public var description: String
    public var author: String
    public var permissions: [String]
    public var isEnabled: Bool
}

public enum PluginValidator {
    public static func validate(jsonData: Data) -> Result<MajorPlugin, Error> {
        do {
            let plugin = try JSONDecoder().decode(MajorPlugin.self, from: jsonData)
            guard !plugin.id.trimmingCharacters(in: .whitespaces).isEmpty,
                  !plugin.name.trimmingCharacters(in: .whitespaces).isEmpty,
                  !plugin.version.trimmingCharacters(in: .whitespaces).isEmpty else {
                throw NSError(domain: "PluginValidator", code: 1, userInfo: [NSLocalizedDescriptionKey: "بيانات الـ Manifest ناقصة (id / name / version مطلوبة)."])
            }
            let forbidden = ["exec_shell", "root_access", "bypass_signing"]
            for p in plugin.permissions where forbidden.contains(p.lowercased()) {
                throw NSError(domain: "PluginValidator", code: 2, userInfo: [NSLocalizedDescriptionKey: "الإضافة تطلب صلاحية غير مسموح بها: \(p)"])
            }
            return .success(plugin)
        } catch {
            return .failure(error)
        }
    }
}

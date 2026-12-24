import Foundation

public struct RepoPackage: Identifiable, Codable, Equatable {
    public var id: String
    public var name: String
    public var version: String
    public var type: String // "theme" or "plugin"
    public var description: String
    public var sha256: String?
}

public struct MajorRepo: Identifiable, Codable, Equatable {
    public var id: UUID
    public var name: String
    public var urlString: String
    public var lastSync: Date?
    public var packages: [RepoPackage]
}

public enum RepositoryClient {
    public static func fetchManifest(from urlString: String) async throws -> [RepoPackage] {
        guard let url = URL(string: urlString), url.scheme == "https" else {
            throw NSError(domain: "RepoClient", code: 1, userInfo: [NSLocalizedDescriptionKey: "يرجى إدخال رابط HTTPS صالح لملف المستودع (JSON)."])
        }
        let (data, resp) = try await URLSession.shared.data(from: url)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard (200...299).contains(code) else {
            throw NSError(domain: "RepoClient", code: code, userInfo: [NSLocalizedDescriptionKey: "فشل جلب المستودع (HTTP \(code))."])
        }
        struct Manifest: Decodable { let packages: [RepoPackage] }
        return try JSONDecoder().decode(Manifest.self, from: data).packages
    }
}

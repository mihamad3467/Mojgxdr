import Foundation

public struct FileLabEntry: Identifiable, Equatable {
    public let id: String
    public let name: String
    public let url: URL
    public let isDirectory: Bool
    public let sizeBytes: Int64
    public let modified: Date
}

public struct IPAInspectionReport: Equatable {
    public let fileName: String
    public let fileSizeBytes: Int64
    public let isValidZipSignature: Bool
    public let entryCount: Int
    public let appBundleName: String?
    public let hasInfoPlist: Bool
    public let sampleEntries: [String]
    public let notes: String
}

public final class FileLabManager {
    public static let shared = FileLabManager()
    public let rootURL: URL

    private init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.rootURL = docs.appendingPathComponent("MajorFileLab", isDirectory: true)
        try? FileManager.default.createDirectory(at: rootURL, withIntermediateDirectories: true)
    }

    public func list(at directory: URL? = nil) -> [FileLabEntry] {
        let dir = directory ?? rootURL
        let fm = FileManager.default
        guard let urls = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey], options: [.skipsHiddenFiles]) else {
            return []
        }
        return urls.compactMap { u in
            let vals = try? u.resourceValues(forKeys: [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey])
            return FileLabEntry(
                id: u.path,
                name: u.lastPathComponent,
                url: u,
                isDirectory: vals?.isDirectory ?? false,
                sizeBytes: Int64(vals?.fileSize ?? 0),
                modified: vals?.contentModificationDate ?? Date()
            )
        }.sorted { ($0.isDirectory ? 0 : 1, $0.name.lowercased()) < ($1.isDirectory ? 0 : 1, $1.name.lowercased()) }
    }

    public func createFolder(named name: String, in directory: URL? = nil) throws -> URL {
        let safe = name.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "/", with: "_")
        let target = (directory ?? rootURL).appendingPathComponent(safe, isDirectory: true)
        try FileManager.default.createDirectory(at: target, withIntermediateDirectories: false)
        return target
    }

    public func importFile(from sourceURL: URL) throws -> URL {
        let accessed = sourceURL.startAccessingSecurityScopedResource()
        defer { if accessed { sourceURL.stopAccessingSecurityScopedResource() } }
        var dest = rootURL.appendingPathComponent(sourceURL.lastPathComponent)
        if FileManager.default.fileExists(atPath: dest.path) {
            let stamp = Int(Date().timeIntervalSince1970)
            let base = sourceURL.deletingPathExtension().lastPathComponent
            let ext = sourceURL.pathExtension
            dest = rootURL.appendingPathComponent(ext.isEmpty ? "\(base)_\(stamp)" : "\(base)_\(stamp).\(ext)")
        }
        try FileManager.default.copyItem(at: sourceURL, to: dest)
        return dest
    }

    public func rename(_ url: URL, to newName: String) throws -> URL {
        let safe = newName.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "/", with: "_")
        let dest = url.deletingLastPathComponent().appendingPathComponent(safe)
        try FileManager.default.moveItem(at: url, to: dest)
        return dest
    }

    public func delete(_ url: URL) throws {
        try FileManager.default.removeItem(at: url)
    }

    public func validateJSON(at url: URL) -> (Bool, String) {
        guard let data = try? Data(contentsOf: url) else { return (false, "تعذّر قراءة الملف.") }
        do {
            let obj = try JSONSerialization.jsonObject(with: data)
            if let dict = obj as? [String: Any] {
                return (true, "JSON صالح (\(dict.count) مفتاح).")
            } else if let arr = obj as? [Any] {
                return (true, "JSON صالح (مصفوفة من \(arr.count) عنصر).")
            }
            return (true, "JSON صالح.")
        } catch {
            return (false, "JSON غير صالح: \(error.localizedDescription)")
        }
    }

    /// Pure Swift ZIP Central Directory parser for honest, read-only IPA/ZIP inspection.
    public func inspectIPA(at url: URL) -> IPAInspectionReport {
        guard let data = try? Data(contentsOf: url, options: .mappedIfSafe) else {
            return IPAInspectionReport(fileName: url.lastPathComponent, fileSizeBytes: 0, isValidZipSignature: false, entryCount: 0, appBundleName: nil, hasInfoPlist: false, sampleEntries: [], notes: "تعذّر قراءة الملف.")
        }
        let size = Int64(data.count)
        let hasPK = data.count >= 4 && data[0] == 0x50 && data[1] == 0x4B
        guard hasPK, data.count >= 22 else {
            return IPAInspectionReport(fileName: url.lastPathComponent, fileSizeBytes: size, isValidZipSignature: false, entryCount: 0, appBundleName: nil, hasInfoPlist: false, sampleEntries: [], notes: "الملف لا يحمل ترويسة ZIP/IPA صالحة.")
        }

        // Scan tail for End of Central Directory (0x06054b50)
        let searchStart = max(0, data.count - 65557)
        var eocdOffset: Int?
        var i = data.count - 22
        while i >= searchStart {
            if data[i] == 0x50 && data[i+1] == 0x4B && data[i+2] == 0x05 && data[i+3] == 0x06 {
                eocdOffset = i
                break
            }
            i -= 1
        }
        guard let eocd = eocdOffset else {
            return IPAInspectionReport(fileName: url.lastPathComponent, fileSizeBytes: size, isValidZipSignature: true, entryCount: 0, appBundleName: nil, hasInfoPlist: false, sampleEntries: [], notes: "الأرشيف تالف أو ناقص (لم يُعثر على فهرس ZIP).")
        }

        func readU16(_ off: Int) -> UInt16 {
            UInt16(data[off]) | (UInt16(data[off+1]) << 8)
        }
        func readU32(_ off: Int) -> UInt32 {
            UInt32(data[off]) | (UInt32(data[off+1]) << 8) | (UInt32(data[off+2]) << 16) | (UInt32(data[off+3]) << 24)
        }

        let totalEntries = Int(readU16(eocd + 10))
        var ptr = Int(readU32(eocd + 16))
        var names: [String] = []
        var appName: String?
        var hasPlist = false

        var count = 0
        while count < totalEntries && ptr + 46 <= data.count {
            guard readU32(ptr) == 0x02014B50 else { break }
            let nameLen = Int(readU16(ptr + 28))
            let extraLen = Int(readU16(ptr + 30))
            let commentLen = Int(readU16(ptr + 32))
            if ptr + 46 + nameLen <= data.count {
                let nameData = data.subdata(in: (ptr + 46)..<(ptr + 46 + nameLen))
                if let name = String(data: nameData, encoding: .utf8) {
                    if names.count < 25 { names.append(name) }
                    if name.hasPrefix("Payload/") {
                        let parts = name.split(separator: "/")
                        if parts.count >= 2 && parts[1].hasSuffix(".app") {
                            appName = String(parts[1])
                            if parts.count == 3 && parts[2] == "Info.plist" { hasPlist = true }
                        }
                    }
                }
            }
            ptr += 46 + nameLen + extraLen + commentLen
            count += 1
        }

        let note = "فحص قراءة فقط (Read-Only): عرض هيكل الحزمة فقط بدون تعديل التوقيع أو تجاوز حماية iOS."
        return IPAInspectionReport(fileName: url.lastPathComponent, fileSizeBytes: size, isValidZipSignature: true, entryCount: totalEntries, appBundleName: appName, hasInfoPlist: hasPlist, sampleEntries: names, notes: note)
    }

    public func diskUsage() -> (usedGB: Double, totalGB: Double) {
        let vals = try? rootURL.resourceValues(forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityKey])
        let total = Double(vals?.volumeTotalCapacity ?? 0) / 1_073_741_824.0
        let avail = Double(vals?.volumeAvailableCapacity ?? 0) / 1_073_741_824.0
        return (max(0, total - avail), max(1, total))
    }
}

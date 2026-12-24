import SwiftUI
import UniformTypeIdentifiers

struct FileLabView: View {
    @EnvironmentObject var store: AppStore
    @State private var entries: [FileLabEntry] = []
    @State private var search = ""
    @State private var showImporter = false
    @State private var showNewFolder = false
    @State private var newFolderName = ""
    @State private var statusMessage = ""
    @State private var selectedIPA: IPAInspectionReport?

    var filtered: [FileLabEntry] {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return entries }
        return entries.filter { $0.name.localizedCaseInsensitiveContains(q) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                let usage = FileLabManager.shared.diskUsage()
                GlassCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("مساحة الجهاز المتاحة").font(.caption).foregroundColor(.secondary)
                            Text(String(format: "%.1f GB / %.1f GB", usage.usedGB, usage.totalGB))
                                .font(.headline.monospacedDigit())
                                .foregroundColor(store.activeTheme.text)
                        }
                        Spacer()
                        Button("استيراد") { showImporter = true }
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(store.activeTheme.accent)
                            .foregroundColor(.black)
                            .clipShape(Capsule())
                        Button("مجلد") { showNewFolder = true }
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(store.activeTheme.surface)
                            .foregroundColor(store.activeTheme.text)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal)

                if !statusMessage.isEmpty {
                    Text(statusMessage).font(.caption).foregroundColor(store.activeTheme.accent).padding(.horizontal)
                }

                List {
                    ForEach(filtered) { item in
                        HStack(spacing: 10) {
                            Image(systemName: item.isDirectory ? "folder.fill" : (item.name.lowercased().hasSuffix(".ipa") ? "doc.zipper" : "doc.fill"))
                                .foregroundColor(store.activeTheme.accent)
                            VStack(alignment: .leading) {
                                Text(item.name).foregroundColor(store.activeTheme.text)
                                Text(item.isDirectory ? "مجلد" : ByteCountFormatter.string(fromByteCount: item.sizeBytes, countStyle: .file))
                                    .font(.caption2).foregroundColor(.secondary)
                            }
                            Spacer()
                            if item.name.lowercased().hasSuffix(".ipa") || item.name.lowercased().hasSuffix(".zip") {
                                Button("فحص") {
                                    selectedIPA = FileLabManager.shared.inspectIPA(at: item.url)
                                }
                                .font(.caption.weight(.bold))
                                .foregroundColor(store.activeTheme.accent)
                            } else if item.name.lowercased().hasSuffix(".json") {
                                Button("تحقق") {
                                    let res = FileLabManager.shared.validateJSON(at: item.url)
                                    statusMessage = res.1
                                }
                                .font(.caption.weight(.bold))
                                .foregroundColor(store.activeTheme.accent)
                            }
                        }
                        .listRowBackground(store.activeTheme.surface)
                        .swipeActions {
                            Button(role: .destructive) {
                                try? FileLabManager.shared.delete(item.url)
                                reload()
                            } label: { Label("حذف", systemImage: "trash") }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .background(store.activeTheme.background.ignoresSafeArea())
            .searchable(text: $search, prompt: "ابحث في الملفات...")
            .navigationTitle("File Lab")
            .onAppear(perform: reload)
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.item]) { res in
                switch res {
                case .success(let url):
                    do {
                        let copied = try FileLabManager.shared.importFile(from: url)
                        statusMessage = "تم استيراد: \(copied.lastPathComponent)"
                        store.log(statusMessage)
                        reload()
                    } catch {
                        statusMessage = "خطأ استيراد: \(error.localizedDescription)"
                    }
                case .failure(let err):
                    statusMessage = "خطأ: \(err.localizedDescription)"
                }
            }
            .alert("مجلد جديد", isPresented: $showNewFolder) {
                TextField("اسم المجلد", text: $newFolderName)
                Button("إنشاء") {
                    guard !newFolderName.isEmpty else { return }
                    _ = try? FileLabManager.shared.createFolder(named: newFolderName)
                    newFolderName = ""
                    reload()
                }
                Button("إلغاء", role: .cancel) {}
            }
            .sheet(item: Binding(
                get: { selectedIPA.map { ReportWrapper(report: $0) } },
                set: { _ in selectedIPA = nil }
            )) { wrap in
                IPAReportSheet(report: wrap.report)
            }
        }
    }

    private func reload() {
        entries = FileLabManager.shared.list()
    }
}

private struct ReportWrapper: Identifiable {
    let id = UUID()
    let report: IPAInspectionReport
}

struct IPAReportSheet: View {
    let report: IPAInspectionReport
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("ملخص الحزمة") {
                    LabeledContent("الاسم", value: report.fileName)
                    LabeledContent("الحجم", value: ByteCountFormatter.string(fromByteCount: report.fileSizeBytes, countStyle: .file))
                    LabeledContent("ترويسة ZIP", value: report.isValidZipSignature ? "صالحة" : "غير صالحة")
                    LabeledContent("عدد العناصر", value: "\(report.entryCount)")
                    LabeledContent("الحزمة", value: report.appBundleName ?? "غير معروف")
                    LabeledContent("Info.plist", value: report.hasInfoPlist ? "موجود" : "غير موجود")
                }
                Section("ملاحظة الأمان") {
                    Text(report.notes).font(.caption).foregroundColor(.secondary)
                }
                Section("عينة من الملفات (حتى 25)") {
                    ForEach(report.sampleEntries, id: \.self) { e in
                        Text(e).font(.caption2.monospaced())
                    }
                }
            }
            .navigationTitle("تقرير IPA")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("إغلاق") { dismiss() } } }
        }
    }
}

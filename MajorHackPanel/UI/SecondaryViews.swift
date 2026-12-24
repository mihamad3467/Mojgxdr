import SwiftUI
import UIKit
import LocalAuthentication

struct TweaksView: View {
    @EnvironmentObject var store: AppStore
    @State private var category = "الكل"

    var shownIndices: [Int] {
        store.tweaks.indices.filter { category == "الكل" || store.tweaks[$0].category == category }
    }

    var body: some View {
        VStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(TweaksCatalog.categories, id: \.self) { c in
                        Button(c) { category = c; store.haptic() }
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(category == c ? store.activeTheme.accent : store.activeTheme.surface)
                            .foregroundColor(category == c ? .black : store.activeTheme.text)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal)
            }
            List {
                ForEach(shownIndices, id: \.self) { i in
                    Toggle(isOn: Binding(
                        get: { store.tweaks[i].isEnabled },
                        set: { val in
                            guard !store.tweaks[i].requiresElevatedAccess else { return }
                            store.tweaks[i].isEnabled = val
                            store.applySystemTweaks()
                            store.persist()
                            store.haptic()
                        }
                    )) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.tweaks[i].title).foregroundColor(store.activeTheme.text)
                            Text(store.tweaks[i].subtitle).font(.caption).foregroundColor(.secondary)
                            Text(store.tweaks[i].requiresElevatedAccess ? "محدود على مستوى النظام" : store.tweaks[i].note)
                                .font(.caption2)
                                .foregroundColor(store.tweaks[i].requiresElevatedAccess ? .orange : store.activeTheme.accent)
                        }
                    }
                    .disabled(store.tweaks[i].requiresElevatedAccess)
                    .tint(store.activeTheme.accent)
                    .listRowBackground(store.activeTheme.surface)
                }
            }
            .scrollContentBackground(.hidden)
        }
        .background(store.activeTheme.background.ignoresSafeArea())
        .navigationTitle("Tweaks Engine")
    }
}

struct AppCustomizerView: View {
    @EnvironmentObject var store: AppStore
    @State private var name = ""
    @State private var scheme = "shortcuts://"

    var body: some View {
        List {
            Section("ملاحظة صادقة") {
                Text("يمكنك بناء مشغّل تطبيقات مخصص عبر روابط URL الرسمية ودليل أيقونات الاختصارات (Shortcuts). تعديل SpringBoard أو التطبيقات الأخرى مباشرة غير متاح لتطبيق عادي.")
                    .font(.caption).foregroundColor(.secondary)
            }
            Section("إضافة اختصار للمشغّل") {
                TextField("الاسم", text: $name)
                TextField("رابط URL Scheme", text: $scheme).autocapitalization(.none)
                Button("إضافة") {
                    guard !name.isEmpty, !scheme.isEmpty else { return }
                    store.shortcuts.append(LauncherShortcut(name: name, urlScheme: scheme, group: "مخصص", icon: "link", isFavorite: false))
                    store.persist()
                    name = ""
                }
                .foregroundColor(store.activeTheme.accent)
            }
            Section("المشغّل المخصص") {
                ForEach(store.shortcuts) { s in
                    Button {
                        if let u = URL(string: s.urlScheme) { UIApplication.shared.open(u) }
                    } label: {
                        HStack {
                            Image(systemName: s.icon).foregroundColor(store.activeTheme.accent)
                            VStack(alignment: .leading) {
                                Text(s.name).foregroundColor(store.activeTheme.text)
                                Text(s.urlScheme).font(.caption2).foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(store.activeTheme.background.ignoresSafeArea())
        .navigationTitle("App Customizer")
    }
}

struct SystemStyleLabView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        List {
            Section("معلومات الجهاز (APIs رسمية)") {
                LabeledContent("الجهاز", value: UIDevice.current.model)
                LabeledContent("النظام", value: "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)")
                LabeledContent("البطارية", value: {
                    UIDevice.current.isBatteryMonitoringEnabled = true
                    let lvl = UIDevice.current.batteryLevel
                    return lvl >= 0 ? "\(Int(lvl * 100))%" : "غير متاح"
                }())
                LabeledContent("مؤقت السكون", value: UIApplication.shared.isIdleTimerDisabled ? "معطّل (مضاء)" : "افتراضي")
            }
            Section("سجل العمليات الأخيرة") {
                if store.actionLog.isEmpty {
                    Text("لا توجد عمليات بعد").foregroundColor(.secondary)
                } else {
                    ForEach(store.actionLog.prefix(20), id: \.self) { Text($0).font(.caption2.monospaced()) }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(store.activeTheme.background.ignoresSafeArea())
        .navigationTitle("System Style Lab")
    }
}

struct RepositoriesView: View {
    @EnvironmentObject var store: AppStore
    @State private var urlStr = ""
    @State private var status = ""

    var body: some View {
        List {
            Section("إضافة مستودع ثيمات/إضافات (HTTPS JSON)") {
                TextField("https://example.com/repo.json", text: $urlStr).autocapitalization(.none)
                Button("جلب والتحقق") {
                    Task {
                        do {
                            let pkgs = try await RepositoryClient.fetchManifest(from: urlStr)
                            store.repos.append(MajorRepo(id: UUID(), name: URL(string: urlStr)?.host ?? "Repo", urlString: urlStr, lastSync: Date(), packages: pkgs))
                            store.persist()
                            status = "تم جلب \(pkgs.count) حزمة."
                        } catch {
                            status = error.localizedDescription
                        }
                    }
                }
                .foregroundColor(store.activeTheme.accent)
                if !status.isEmpty { Text(status).font(.caption).foregroundColor(.secondary) }
            }
            Section("المستودعات المحفوظة") {
                ForEach(store.repos) { r in
                    VStack(alignment: .leading) {
                        Text(r.name).font(.headline)
                        Text(r.urlString).font(.caption2).foregroundColor(.secondary)
                        Text("الحزم: \(r.packages.count)").font(.caption)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(store.activeTheme.background.ignoresSafeArea())
        .navigationTitle("Repositories")
    }
}

struct PluginsView: View {
    @EnvironmentObject var store: AppStore
    @State private var jsonInput = ""
    @State private var status = ""

    var body: some View {
        List {
            Section("استيراد Manifest إضافة (JSON آمن)") {
                TextEditor(text: $jsonInput).frame(minHeight: 110).font(.caption.monospaced())
                Button("فحص وإضافة") {
                    guard let d = jsonInput.data(using: .utf8) else { return }
                    switch PluginValidator.validate(jsonData: d) {
                    case .success(let p):
                        store.plugins.append(p)
                        store.persist()
                        status = "تم التحقق وإضافة: \(p.name)"
                        jsonInput = ""
                    case .failure(let e):
                        status = e.localizedDescription
                    }
                }
                .foregroundColor(store.activeTheme.accent)
                if !status.isEmpty { Text(status).font(.caption).foregroundColor(.secondary) }
            }
            Section("الإضافات المسجّلة") {
                ForEach(store.plugins.indices, id: \.self) { i in
                    Toggle(isOn: Binding(
                        get: { store.plugins[i].isEnabled },
                        set: { store.plugins[i].isEnabled = $0; store.persist() }
                    )) {
                        VStack(alignment: .leading) {
                            Text("\(store.plugins[i].name) v\(store.plugins[i].version)")
                            Text(store.plugins[i].description).font(.caption).foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(store.activeTheme.background.ignoresSafeArea())
        .navigationTitle("Plugins")
    }
}

struct AutomationView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        List {
            Section("تكامل Apple Shortcuts الرسمي") {
                Button("فتح تطبيق الاختصارات") {
                    if let u = URL(string: "shortcuts://") { UIApplication.shared.open(u) }
                }
                Button("إنشاء اختصار جديد") {
                    if let u = URL(string: "shortcuts://create-shortcut") { UIApplication.shared.open(u) }
                }
            }
            Section("القيود") {
                Text("iOS لا يسمح بتنفيذ مهام خلفية غير مقيدة لتطبيقات عادية؛ يتم الأتمتة عبر Shortcuts أو App Intents بموافقة المستخدم.")
                    .font(.caption).foregroundColor(.secondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(store.activeTheme.background.ignoresSafeArea())
        .navigationTitle("Automation")
    }
}

struct BackupView: View {
    @EnvironmentObject var store: AppStore
    @State private var jsonBox = ""
    @State private var status = ""

    var body: some View {
        List {
            Section("النسخ الاحتياطي") {
                Button("توليد نسخة JSON") {
                    do {
                        jsonBox = try store.exportBackupJSON()
                        status = "تم إنشاء النسخة الاحتياطية."
                    } catch { status = error.localizedDescription }
                }
                Button("استعادة من JSON") {
                    do {
                        try store.restoreBackupJSON(jsonBox)
                        status = "تمت الاستعادة بنجاح."
                    } catch { status = error.localizedDescription }
                }
                if !status.isEmpty { Text(status).font(.caption).foregroundColor(store.activeTheme.accent) }
            }
            Section("محتوى النسخة") {
                TextEditor(text: $jsonBox).frame(minHeight: 200).font(.caption2.monospaced())
            }
        }
        .scrollContentBackground(.hidden)
        .background(store.activeTheme.background.ignoresSafeArea())
        .navigationTitle("Backup & Restore")
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: AppStore
    @State private var apiKeyInput = ""
    @State private var status = ""
    @State private var liveModels: [String] = []
    @State private var checkingModels = false

    var body: some View {
        List {
            Section("Google Gemini API (مخزّن في Keychain)") {
                HStack {
                    Text("الحالة")
                    Spacer()
                    Text(store.apiKeyConfigured ? KeychainStore.masked(store.currentAPIKey()) : "غير مضاف")
                        .font(.caption.monospaced())
                        .foregroundColor(store.apiKeyConfigured ? .green : .orange)
                }
                SecureField("ألصق مفتاح Gemini API هنا", text: $apiKeyInput)
                Button("حفظ المفتاح في Keychain") {
                    _ = store.saveAPIKey(apiKeyInput)
                    apiKeyInput = ""
                    status = "تم التحديث بأمان."
                }
                .foregroundColor(store.activeTheme.accent)

                Button {
                    Task {
                        checkingModels = true
                        do {
                            liveModels = try await store.gemini.listModels(apiKey: store.currentAPIKey())
                            status = "تم جلب \(liveModels.count) نموذج متاح من Google!"
                        } catch {
                            status = error.localizedDescription
                        }
                        checkingModels = false
                    }
                } label: {
                    HStack {
                        Text("التحقق من النماذج المتاحة من Google")
                        if checkingModels { Spacer(); ProgressView() }
                    }
                }
                if !status.isEmpty { Text(status).font(.caption).foregroundColor(.secondary) }
                if !liveModels.isEmpty {
                    ForEach(liveModels.prefix(12), id: \.self) { m in
                        Text(m).font(.caption2.monospaced())
                    }
                }
            }

            Section("أمان الإنتاج") {
                Text("ملاحظة: لتوزيع التطبيق على مستخدمين متعددين، الأفضل وضع مفتاح Gemini API خلف Backend Proxy (مثل Cloudflare Worker) وعدم تضمينه داخل ملف IPA أبداً.")
                    .font(.caption).foregroundColor(.secondary)
            }

            Section("المطور") {
                Link("حساب المطور الرسمي على تلغرام (@Maj_ors0)", destination: URL(string: store.devTelegramURL)!)
                    .foregroundColor(store.activeTheme.accent)
            }
        }
        .scrollContentBackground(.hidden)
        .background(store.activeTheme.background.ignoresSafeArea())
        .navigationTitle("Settings")
    }
}

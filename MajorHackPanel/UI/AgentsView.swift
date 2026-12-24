import SwiftUI

struct AgentsView: View {
    @EnvironmentObject var store: AppStore
    @State private var search = ""

    var filtered: [AgentConfig] {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return store.agents }
        return store.agents.filter { $0.name.localizedCaseInsensitiveContains(q) || $0.role.localizedCaseInsensitiveContains(q) }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filtered) { agent in
                    NavigationLink {
                        AgentChatView(agentID: agent.id)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: agent.icon)
                                .font(.system(size: 20))
                                .foregroundColor(store.activeTheme.accent)
                                .frame(width: 36, height: 36)
                                .background(store.activeTheme.accent.opacity(0.14))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(agent.name).font(.headline).foregroundColor(store.activeTheme.text)
                                Text(agent.role).font(.caption).foregroundColor(.secondary).lineLimit(1)
                                Text("Model: \(agent.model)").font(.caption2.monospaced()).foregroundColor(store.activeTheme.accent)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .listRowBackground(store.activeTheme.surface)
                }
            }
            .scrollContentBackground(.hidden)
            .background(store.activeTheme.background.ignoresSafeArea())
            .searchable(text: $search, prompt: "ابحث عن وكيل...")
            .navigationTitle("AI Agents (\(store.agents.count))")
        }
    }
}

struct AgentChatView: View {
    @EnvironmentObject var store: AppStore
    let agentID: String

    @State private var input = ""
    @State private var sending = false
    @State private var showConfig = false
    @State private var lastUsage = ""

    private var agentIndex: Int? { store.agents.firstIndex(where: { $0.id == agentID }) }
    private var agent: AgentConfig { agentIndex.map { store.agents[$0] } ?? AgentRegistry.allDefaults[0] }
    private var messages: [AgentMessage] { store.agentHistories[agentID] ?? [] }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(spacing: 10) {
                    if messages.isEmpty {
                        GlassCard {
                            VStack(spacing: 6) {
                                Image(systemName: agent.icon).font(.title).foregroundColor(store.activeTheme.accent)
                                Text(agent.role).font(.subheadline).foregroundColor(.secondary).multilineTextAlignment(.center)
                                Text("النموذج: \(agent.model)").font(.caption.monospaced()).foregroundColor(store.activeTheme.accent)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    ForEach(messages) { msg in
                        HStack {
                            if msg.role == "user" { Spacer(minLength: 40) }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(msg.text)
                                    .font(.callout)
                                    .foregroundColor(msg.role == "error" ? .red : store.activeTheme.text)
                                    .textSelection(.enabled)
                                if !msg.modelUsed.isEmpty {
                                    Text(msg.modelUsed).font(.caption2.monospaced()).foregroundColor(.secondary)
                                }
                            }
                            .padding(12)
                            .background(msg.role == "user" ? store.activeTheme.accent.opacity(0.28) : store.activeTheme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            if msg.role != "user" { Spacer(minLength: 40) }
                        }
                    }
                }
                .padding()
            }

            if !lastUsage.isEmpty {
                Text(lastUsage).font(.caption2).foregroundColor(.secondary).padding(.bottom, 2)
            }

            HStack(spacing: 8) {
                TextField("اكتب أمرك للوكيل...", text: $input, axis: .vertical)
                    .padding(10)
                    .background(store.activeTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                Button {
                    Task { await send() }
                } label: {
                    if sending {
                        ProgressView().tint(.white).frame(width: 42, height: 42)
                    } else {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(store.activeTheme.accent)
                    }
                }
                .disabled(sending || input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding()
            .background(store.activeTheme.background)
        }
        .background(store.activeTheme.background.ignoresSafeArea())
        .navigationTitle(agent.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showConfig = true } label: { Image(systemName: "slider.horizontal.3") }
            }
        }
        .sheet(isPresented: $showConfig) {
            if let idx = agentIndex {
                AgentConfigSheet(agent: $store.agents[idx]) {
                    store.persist()
                }
            }
        }
    }

    private func send() async {
        let prompt = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty else { return }
        input = ""
        sending = true
        var hist = messages
        hist.append(AgentMessage(role: "user", text: prompt))
        store.agentHistories[agentID] = hist
        if store.isTweakEnabled("auto_log_history") { store.persist() }

        do {
            let res = try await store.gemini.generate(
                apiKey: store.currentAPIKey(),
                agent: agent,
                history: hist.dropLast(),
                userPrompt: prompt
            )
            hist.append(AgentMessage(role: "model", text: res.text, modelUsed: res.model))
            if let u = res.usage, let t = u.totalTokenCount {
                lastUsage = "Tokens: \(t) (prompt \(u.promptTokenCount ?? 0) / output \(u.candidatesTokenCount ?? 0))"
            }
            store.log("استجابة من \(agent.name) عبر \(res.model)")
        } catch {
            hist.append(AgentMessage(role: "error", text: error.localizedDescription))
            store.log("خطأ في \(agent.name): \(error.localizedDescription)")
        }
        store.agentHistories[agentID] = hist
        if store.isTweakEnabled("auto_log_history") { store.persist() }
        sending = false
    }
}

struct AgentConfigSheet: View {
    @Binding var agent: AgentConfig
    let onSave: () -> Void
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("النموذج (مستقل لهذا الوكيل)") {
                    TextField("gemini-2.5-flash", text: $agent.model)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    Stepper("Temperature: \(agent.temperature, specifier: "%.1f")", value: $agent.temperature, in: 0.0...2.0, step: 0.1)
                    Stepper("Max Tokens: \(agent.maxTokens)", value: $agent.maxTokens, in: 256...8192, step: 256)
                }
                Section("تعليمات النظام (System Instruction)") {
                    TextEditor(text: $agent.systemInstruction).frame(minHeight: 150)
                }
            }
            .navigationTitle("إعدادات \(agent.name)")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("حفظ") { onSave(); dismiss() }
                }
            }
        }
    }
}

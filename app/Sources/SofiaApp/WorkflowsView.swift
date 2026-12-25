import SofiaClient
import SofiaCore
import SwiftUI

struct SofiaWorkflow: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var prompt: String
    var category: String
    var pinned: Bool
}

@MainActor
final class WorkflowsStore: ObservableObject {
    @Published var items: [SofiaWorkflow] = []
    private let key = "sofia.workflows.v1"

    static let defaults: [SofiaWorkflow] = [
        SofiaWorkflow(id: "wf-1", name: "Summarize Active Window", prompt: "Read the current screen and summarize the key points clearly", category: "Productivity", pinned: true),
        SofiaWorkflow(id: "wf-2", name: "Morning Inbox Triage", prompt: "Scan my open email inbox and highlight urgent messages needing a reply", category: "Communication", pinned: true),
        SofiaWorkflow(id: "wf-3", name: "Find & Click Primary Action", prompt: "Locate the primary submit or continue button on screen and highlight it", category: "Navigation", pinned: false),
    ]

    init() {
        if let data = AppState.store.data(forKey: key),
           let decoded = try? JSONDecoder().decode([SofiaWorkflow].self, from: data), !decoded.isEmpty {
            items = decoded
        } else {
            items = Self.defaults
        }
    }

    func save() {
        if let data = try? JSONEncoder().encode(items) {
            AppState.store.set(data, forKey: key)
        }
    }

    func add(name: String, prompt: String, category: String) {
        let item = SofiaWorkflow(
            id: UUID().uuidString,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            prompt: prompt.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category.isEmpty ? "Custom" : category,
            pinned: true
        )
        items.insert(item, at: 0)
        save()
    }

    func delete(_ id: String) {
        items.removeAll { $0.id == id }
        save()
    }
}

/// Saved Workflows & Routines Library (700 x 500).
struct WorkflowsView: View {
    @ObservedObject var state: AppState
    @StateObject private var store = WorkflowsStore()
    @ViewState private var newName = ""
    @ViewState private var newPrompt = ""
    @ViewState private var newCategory = "Custom"
    @ViewState private var showingAdd = false
    @Environment(\.onboardingStatic) private var isStatic

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                DropMark(size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    SofiaSectionLabel("Sofia // Routines")
                    Text("Saved Workflows").font(T.display).foregroundStyle(P.ink)
                }
                Spacer()
                Button { showingAdd.toggle() } label: {
                    Label(showingAdd ? "Close" : "New Routine", systemImage: showingAdd ? "xmark" : "plus")
                }
                .buttonStyle(PrimaryButton())
            }
            .padding(20)
            .background(P.surface)

            Divider().overlay(P.hairline)

            if showingAdd {
                VStack(alignment: .leading, spacing: 10) {
                    SofiaSectionLabel("Create Routine")
                    TextField("Routine name (e.g. Export Weekly Report)", text: $newName)
                        .textFieldStyle(.roundedBorder)
                    TextField("Instruction for Sofia…", text: $newPrompt)
                        .textFieldStyle(.roundedBorder)
                    HStack {
                        TextField("Category", text: $newCategory)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 160)
                        Spacer()
                        Button("Save Routine") {
                            guard !newName.isEmpty, !newPrompt.isEmpty else { return }
                            store.add(name: newName, prompt: newPrompt, category: newCategory)
                            newName = ""; newPrompt = ""; showingAdd = false
                        }
                        .buttonStyle(PrimaryButton())
                    }
                }
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 16).fill(P.surface))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(P.blueBorder, lineWidth: 1))
                .padding(16)
            }

            if isStatic {
                workflowList
                Spacer(minLength: 0)
            } else {
                ScrollView { workflowList }
            }
        }
        .frame(width: 700, height: 500)
        .background(P.surfaceSunken)
    }

    private var workflowList: some View {
        LazyVStack(spacing: 10) {
            ForEach(store.items) { wf in
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text(wf.name).font(T.title).foregroundStyle(P.ink)
                            SofiaBadge(text: wf.category)
                        }
                        Text(wf.prompt).font(T.callout).foregroundStyle(P.ink2).lineLimit(2)
                    }
                    Spacer()
                    Button("Run") { state.ask(wf.prompt) }
                        .buttonStyle(PrimaryButton())
                    Button {
                        store.delete(wf.id)
                    } label: {
                        Image(systemName: "trash").font(.system(size: 12)).foregroundStyle(P.ink3)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Delete \(wf.name)")
                }
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 16).fill(P.surface))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(P.hairline, lineWidth: 1))
                .shadow(color: Color.black.opacity(0.03), radius: 6, y: 2)
            }
        }
        .padding(20)
    }
}

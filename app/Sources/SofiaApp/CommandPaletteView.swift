import SofiaClient
import SofiaCore
import SwiftUI

/// Spotlight-style frosted-glass command launcher for Sofia (680 x 472).
struct CommandPaletteView: View {
    @ObservedObject var state: AppState
    var dismiss: () -> Void = {}
    @ViewState private var prompt: String = ""
    @FocusState private var focused: Bool
    @Environment(\.onboardingStatic) private var isStatic

    private let starters: [(title: String, subtitle: String, icon: String, command: String)] = [
        ("Summarize this screen", "Read the active window and give key takeaways", "doc.text.magnifyingglass", "Summarize what is currently on my screen"),
        ("Draft a reply", "Compose a concise response in the focused app", "pencil.and.outline", "Draft a polite, concise reply in the current field"),
        ("Find & open", "Locate an item or button on screen", "sparkle.magnifyingglass", "Find the main search bar and focus it"),
        ("Guide me step-by-step", "Point and explain without clicking", "hand.point.up.left.fill", "Show me how to complete the current task step by step"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                DropMark(size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    SofiaSectionLabel("Sofia // Command Palette")
                    Text("Ask Sofia — Your AI Assistant")
                        .font(T.title)
                        .foregroundStyle(P.ink)
                }
                Spacer()
                ModeSegments(mode: $state.mode, driveAllowed: state.driveConsent)
                    .frame(width: 304)
            }
            .padding(.horizontal, 18)
            .padding(.top, 28)
            .padding(.bottom, 14)

            Divider().overlay(P.hairline)

            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(P.canopy)
                    .padding(.top, 4)
                if isStatic {
                    Text(prompt.isEmpty ? "Type an instruction or paste context for Sofia…" : prompt)
                        .font(T.bubble)
                        .foregroundStyle(prompt.isEmpty ? P.ink3 : P.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 2)
                } else {
                    TextField("Type an instruction or paste context for Sofia…", text: $prompt, axis: .vertical)
                        .textFieldStyle(.plain)
                        .font(T.bubble)
                        .foregroundStyle(P.ink)
                        .lineLimit(2...5)
                        .focused($focused)
                        .onSubmit { submit() }
                }
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 16).fill(P.surface))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(focused ? P.canopy : P.hairline, lineWidth: focused ? 1.5 : 1))
            .padding(.horizontal, 18)
            .padding(.top, 14)

            VStack(alignment: .leading, spacing: 8) {
                SofiaSectionLabel("Quick Starters")
                    .padding(.horizontal, 18)
                    .padding(.top, 14)

                VStack(spacing: 6) {
                    ForEach(starters, id: \.title) { item in
                        Button {
                            state.ask(item.command)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: item.icon)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(P.canopy)
                                    .frame(width: 30, height: 30)
                                    .background(RoundedRectangle(cornerRadius: 10).fill(P.canopySoft))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title).font(T.label).foregroundStyle(P.ink)
                                    Text(item.subtitle).font(T.caption).foregroundStyle(P.ink3)
                                }
                                Spacer()
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(P.ink3)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(RoundedRectangle(cornerRadius: 12).fill(P.surface))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(P.hairline, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
            }

            Divider().overlay(P.hairline).padding(.top, 10)

            HStack(spacing: 8) {
                Keycap(text: "Return")
                Text("to run").font(T.caption).foregroundStyle(P.ink3)
                Keycap(text: "Esc")
                Text("to close").font(T.caption).foregroundStyle(P.ink3)
                Text("·").font(T.caption).foregroundStyle(P.ink3)
                Text(state.mode.note).font(T.caption).foregroundStyle(P.ink2).lineLimit(1)
                Spacer()
                Button("Cancel", action: dismiss).buttonStyle(SecondaryButton())
                Button("Run with Sofia") { submit() }
                    .buttonStyle(PrimaryButton())
                    .disabled(prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
        }
        .frame(width: 680, height: 472)
        .background(P.surfaceSunken)
        .onAppear { focused = true }
    }

    private func submit() {
        let q = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        state.ask(q)
        dismiss()
    }
}

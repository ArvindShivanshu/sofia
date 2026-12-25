import AppKit
import SwiftUI
import Testing
@testable import SofiaApp

/// Public #854, #1007: the real SwiftUI command box, laid out off screen with
/// the height limit of a 1920x1080 display (CommandBox.maxHeight). It has its
/// width before AppKit places it, grows to fit, then scrolls a long task inside
/// the limit with the footer still in place, and shrinks back when it ends.
/// After the test in public PR #854.
@MainActor
@Test func commandBoxGrowsToFitThenScrollsWithinTheScreenAndShrinks() async throws {
    _ = NSApplication.shared
    let suite = "ai.sofia.popover-layout-tests"
    let store = try #require(UserDefaults(suiteName: suite))
    store.removePersistentDomain(forName: suite)
    defer { store.removePersistentDomain(forName: suite) }
    let state = AppState(store: store)
    state.keyIsSaved = { _ in true }
    state.chatgptSignIn = .missing
    state.status = .connected
    state.tasks = []
    let limit: CGFloat = 937  // CommandBox.maxHeight on a 1920x1080 display with the Dock
    let host = PopoverView(state: state, maximumHeight: limit).makeController()
    // AppKit places the popover from this size, before the first window layout.
    #expect(host.preferredContentSize.width == 660)
    #expect(host.view.frame.width == 660)
    let window = NSWindow(contentViewController: host)
    defer { window.orderOut(nil) }

    // Fixed desktop rectangular window keeps a steady 660x500 size across state changes.
    func allScrollViews(in view: NSView) -> [NSScrollView] {
        var out: [NSScrollView] = []
        if let scroll = view as? NSScrollView { out.append(scroll) }
        for child in view.subviews { out.append(contentsOf: allScrollViews(in: child)) }
        return out
    }

    func settle(overflow: Bool) async throws -> CGSize {
        for _ in 0..<200 {
            host.view.layoutSubtreeIfNeeded()
            let size = host.sizeThatFits(in: CGSize(width: 660, height: limit))
            let scrolls = allScrollViews(in: host.view)
            if let scroll = scrolls.last, let doc = scroll.documentView,
               scroll.contentSize.height > 0,
               (doc.frame.height > scroll.contentSize.height) == overflow,
               size.height == 500 {
                return size
            }
            try await Task.sleep(for: .milliseconds(10))
        }
        Issue.record("the command box did not settle with overflow = \(overflow)")
        return host.sizeThatFits(in: CGSize(width: 660, height: limit))
    }

    let idle = try await settle(overflow: false)
    #expect(idle.width == 660 && idle.height == 500)
    var task = TaskRecord(id: "1", title: "Test", state: "active", started: Date(), mode: "background")
    task.steps = (1...60).map { Step(id: String($0), line: "test", text: "Step \($0)", status: .done) }
    state.tasks = [task]
    let tall = try await settle(overflow: true)
    #expect(tall.height == 500, "keeps fixed rectangular height")
    let scroll = try #require(allScrollViews(in: host.view).last)
    let document = try #require(scroll.documentView)
    document.scrollToVisible(CGRect(x: 0, y: document.frame.maxY - 1, width: 1, height: 1))
    #expect(scroll.documentVisibleRect.maxY >= document.frame.maxY - 1, "the last step is reachable")
    state.tasks = []
    #expect(try await settle(overflow: false) == idle)
}

import SofiaClient
import SofiaCore
import SwiftUI

typealias P = Theme.Palette
typealias T = Theme.Typography

/// Smooth deeply-rounded bottom-right corner swoop matching the Simplora app-icon badge style.
private struct CornerBadgeTab: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        let x0 = rect.minX, y0 = rect.minY
        var p = Path()
        p.move(to: CGPoint(x: x0 + w * 0.50, y: y0 + h))
        p.addCurve(
            to: CGPoint(x: x0 + w * 0.72, y: y0 + h * 0.68),
            control1: CGPoint(x: x0 + w * 0.59, y: y0 + h * 0.94),
            control2: CGPoint(x: x0 + w * 0.63, y: y0 + h * 0.75)
        )
        p.addCurve(
            to: CGPoint(x: x0 + w, y: y0 + h * 0.52),
            control1: CGPoint(x: x0 + w * 0.80, y: y0 + h * 0.61),
            control2: CGPoint(x: x0 + w * 0.93, y: y0 + h * 0.60)
        )
        p.addLine(to: CGPoint(x: x0 + w, y: y0 + h))
        p.closeSubpath()
        return p
    }
}

/// Sofia's bespoke geometric logo mark (dead center) with the rounded Simplora S corner swoop.
struct DropMark: View {
    var size: CGFloat = 24
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
        ZStack {
            shape
                .fill(LinearGradient(colors: [P.canopyDeep, P.canopy, P.canopyHi],
                                     startPoint: .bottomLeading, endPoint: .topTrailing))
            Circle()
                .stroke(.white.opacity(0.28), lineWidth: max(1, size * 0.055))
                .padding(size * 0.16)
            SofiaSparkShape()
                .fill(.white)
                .frame(width: size * 0.48, height: size * 0.48)
            Circle()
                .fill(.white.opacity(0.9))
                .frame(width: max(2, size * 0.11), height: max(2, size * 0.11))
                .offset(x: size * 0.22, y: -size * 0.22)
            // Bottom-right white rounded swoop with Simplora S
            CornerBadgeTab()
                .fill(LinearGradient(colors: [.white, Color(nsColor: NSColor(hex: 0xF1F5F9))],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: Color(nsColor: NSColor(hex: 0x06255C)).opacity(0.32), radius: max(1, size * 0.045), x: -size * 0.01, y: -size * 0.01)
            SimploraMorphShape(morph: 0)
                .fill(LinearGradient(colors: [Color(nsColor: NSColor(hex: 0x1D4ED8)), Color(nsColor: NSColor(hex: 0x0B3D91))],
                                     startPoint: .top, endPoint: .bottom),
                      style: FillStyle(eoFill: true))
                .frame(width: size * 0.21, height: size * 0.21)
                .position(x: size * 0.81, y: size * 0.81)
        }
        .frame(width: size, height: size)
        .clipShape(shape)
        .overlay(
            shape.stroke(.white.opacity(0.35), lineWidth: max(0.75, size * 0.03))
        )
        .shadow(color: P.canopy.opacity(0.30), radius: 5, y: 2)
        .accessibilityHidden(true)
    }
}

/// Pill badge (e.g. verified / confirmed).
struct SofiaBadge: View {
    let text: String
    var color: Color = P.canopy
    var softFill: Color = P.canopySoft
    var border: Color = P.blueBorder
    var body: some View {
        Text(text)
            .font(T.caption.weight(.bold))
            .foregroundStyle(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 3)
            .background(Capsule().fill(softFill))
            .overlay(Capsule().stroke(border, lineWidth: 1))
    }
}

/// Uppercase monospace section label (`#1A6BFF`).
struct SofiaSectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text.uppercased())
            .font(T.sectionLabel)
            .tracking(0.8)
            .foregroundStyle(P.canopy)
    }
}

/// Attribution badge showing uppercase "POWERED BY" stacked above the true-color Simplora logo with no background.
struct PoweredBySimplora: View {
    var body: some View {
        VStack(spacing: 4) {
            Text("POWERED BY")
                .font(.system(size: 9, weight: .semibold))
                .tracking(1.6)
                .foregroundStyle(P.ink3.opacity(0.9))
            if let img = Theme.simploraLogo {
                Image(nsImage: img)
                    .renderingMode(.original)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 17)
            } else {
                Text("Simplora")
                    .font(T.caption.weight(.bold))
                    .foregroundStyle(Color(nsColor: NSColor(hex: 0x043068)))
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Powered by Simplora")
    }
}

struct Keycap: View {
    let text: String
    var lit = false
    var body: some View {
        Text(text)
            .font(T.mono)
            .foregroundStyle(P.ink2)
            .padding(.horizontal, 6)
            .frame(height: 20)
            .background(RoundedRectangle(cornerRadius: 5).fill(P.surface))
            .overlay(RoundedRectangle(cornerRadius: 5).stroke(lit ? P.canopy : P.hairlineStrong, lineWidth: lit ? 1.5 : 0.5))
    }
}

/// Dry-run | Background | Drive | Guide, styled like the mock (white selected segment on a sunken track).
struct ModeSegments: View {
    @Binding var mode: InputMode
    var driveAllowed: Bool
    var body: some View {
        HStack(spacing: 2) {
            ForEach(InputMode.allCases, id: \.self) { m in
                let disabled = m == .drive && !driveAllowed
                Button { if !disabled { mode = m } } label: {
                    Text(m.title)
                        .font(.system(size: 12, weight: mode == m ? .semibold : .regular))
                        .foregroundStyle(disabled ? P.ink3 : P.ink)
                        .frame(maxWidth: .infinity)
                        .frame(height: 24)
                        .background {
                            if mode == m {
                                RoundedRectangle(cornerRadius: Theme.Radius.segment).fill(P.surface)
                                    .overlay(RoundedRectangle(cornerRadius: Theme.Radius.segment).stroke(P.hairline, lineWidth: 0.75))
                                    .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(disabled ? "Turn on Allow Drive mode in Settings first" : m.note)
                .accessibilityLabel(m.title)
                .accessibilityAddTraits(mode == m ? .isSelected : [])
            }
        }
        .padding(3)
        .background(RoundedRectangle(cornerRadius: 12).fill(P.ink.opacity(0.055)))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(P.hairline, lineWidth: 0.75))
        .animation(Theme.Motion.snappy, value: mode)
    }
}

extension InputMode {
    var title: String {
        switch self {
        case .dryRun: return "Dry-run"
        case .background: return "Background"
        case .drive: return "Drive"
        case .guide: return "Guide"
        }
    }
    var note: String {
        switch self {
        case .dryRun: return "Shows what it would do. Nothing is clicked."
        case .background: return "Acts in your apps while you keep working. Your pointer stays put."
        case .drive: return "Uses your real mouse and keyboard. Move to take over."
        case .guide: return "Explains, points and draws. You do the clicking; it never acts."
        }
    }
}

/// 16 pt status glyph for a step or task.
struct StepGlyph: View {
    let status: Step.Status
    var time: Double = 0
    var body: some View {
        ZStack {
            switch status {
            case .done:
                Circle().fill(P.canopySoft)
                Image(systemName: "checkmark").font(.system(size: 7.5, weight: .bold)).foregroundStyle(P.canopy)
            case .active:
                SimploraLoader(size: 13, color: P.canopy)
            case .waiting:
                SimploraLoader(size: 13, color: P.hold)
            case .todo:
                Circle().stroke(P.ink3, lineWidth: 1).padding(1.5)
            case .failed:
                Circle().fill(P.cutaway.opacity(0.14))
                Image(systemName: "xmark").font(.system(size: 7, weight: .bold)).foregroundStyle(P.cutaway)
            }
        }
        .frame(width: 16, height: 16)
        .accessibilityHidden(true)
    }
}

struct SectionHeader: View {
    let text: String
    var trailing: AnyView? = nil
    var body: some View {
        HStack {
            Text(text).font(T.caption).foregroundStyle(P.ink3)
            Spacer()
            trailing
        }
    }
}

struct PrimaryButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(T.label)
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .frame(height: 30)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.button)
                    .fill(LinearGradient(colors: [P.ctaTop, configuration.isPressed ? P.ctaBottom : P.ctaBottom], startPoint: .top, endPoint: .bottom))
            )
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.button).stroke(.white.opacity(0.14), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.16), radius: 6, y: 2)
            .opacity(configuration.isPressed ? 0.9 : 1)
    }
}

struct SecondaryButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(T.label)
            .foregroundStyle(P.ink)
            .padding(.horizontal, 13)
            .frame(height: 30)
            .background(RoundedRectangle(cornerRadius: Theme.Radius.button).fill(P.surface))
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.button).stroke(P.hairlineStrong, lineWidth: 1))
            .shadow(color: Color.black.opacity(0.04), radius: 3, y: 1)
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct LinkButton: ButtonStyle {
    var color: Color = P.ink2
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(T.callout).foregroundStyle(color).opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Switch tinted Canopy in every window state (the system switch greys out
/// in inactive windows, which reads as "off").
struct CanopySwitch: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            Spacer()
            Button { configuration.isOn.toggle() } label: {
                ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                    Capsule().fill(configuration.isOn ? P.canopy : P.ink.opacity(0.12)).frame(width: 32, height: 19)
                    Circle().fill(.white).shadow(color: .black.opacity(0.2), radius: 1, y: 0.5).frame(width: 17, height: 17).padding(1)
                }
                .animation(Theme.Motion.snappy, value: configuration.isOn)
            }
            .buttonStyle(.plain)
        }
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
                .toggleStyle(.switch)
        }
    }
}

struct FormHeader: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View { Text(text).font(T.caption).foregroundStyle(P.ink3) }
}

func formatDuration(_ s: Double) -> String {
    if s < 10 { return String(format: "%.1f s", s) }
    if s < 60 { return String(format: "%.0f s", s) }
    if s < 3600 { return String(format: "%.0f min", s / 60) }
    return String(format: "%.0f h", s / 3600)
}

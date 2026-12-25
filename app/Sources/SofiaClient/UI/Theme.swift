import AppKit
import CoreText
import SwiftUI

/// Sofia design tokens. Every colour, font,
/// radius, spring and timing used by the overlay and the app comes from here.
public enum Theme {
    /// Register bundled Plus Jakarta Sans, Inter, and JetBrains Mono fonts once.
    nonisolated(unsafe) private static var fontsRegistered = false
    public static func registerFonts() {
        guard !fontsRegistered else { return }
        fontsRegistered = true
        let exts = ["ttf", "otf"]
        for ext in exts {
            for url in Bundle.module.urls(forResourcesWithExtension: ext, subdirectory: "Fonts") ?? [] {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
            for url in Bundle.module.urls(forResourcesWithExtension: ext, subdirectory: nil) ?? [] {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }

    private static func font(_ family: String, size: CGFloat, weight: Font.Weight = .regular, fallbackDesign: Font.Design = .default) -> Font {
        registerFonts()
        let psName: String
        switch family {
        case "PlusJakartaSans":
            switch weight {
            case .heavy, .black: psName = "PlusJakartaSans-ExtraBold"
            case .bold: psName = "PlusJakartaSans-Bold"
            case .semibold: psName = "PlusJakartaSans-SemiBold"
            case .medium: psName = "PlusJakartaSans-Medium"
            default: psName = "PlusJakartaSans-Medium"
            }
        case "JetBrainsMono":
            switch weight {
            case .bold, .heavy: psName = "JetBrainsMono-Bold"
            case .semibold: psName = "JetBrainsMono-SemiBold"
            case .medium: psName = "JetBrainsMono-Medium"
            default: psName = "JetBrainsMono-Regular"
            }
        default:
            switch weight {
            case .bold, .heavy: psName = "Inter-Bold"
            case .semibold: psName = "Inter-SemiBold"
            case .medium: psName = "Inter-Medium"
            default: psName = "Inter-Regular"
            }
        }
        if NSFont(name: psName, size: size) != nil {
            return .custom(psName, size: size)
        }
        return .system(size: size, weight: weight, design: fallbackDesign)
    }

    /// Light/dark colour from two hex values (alpha optional).
    static func dynamic(_ light: UInt32, _ dark: UInt32, la: CGFloat = 1, da: CGFloat = 1) -> Color {
        Color(nsColor: NSColor(name: nil) { app in
            let isDark = app.bestMatch(from: [.darkAqua, .vibrantDark, .accessibilityHighContrastDarkAqua]) != nil
            return isDark ? NSColor(hex: dark, alpha: da) : NSColor(hex: light, alpha: la)
        })
    }

    public static var simploraLogo: NSImage? {
        guard let url = Bundle.module.url(forResource: "simplora-logo", withExtension: "png") else { return nil }
        return NSImage(contentsOf: url)
    }

    public enum Palette {
        // Sofia primary electric blue & royal navy tokens
        public static let canopy = dynamic(0x1A6BFF, 0x3B82F6)
        public static let canopyHi = dynamic(0x60A5FA, 0x60A5FA)
        public static let canopyDeep = dynamic(0x0B3D91, 0x1D4ED8)
        public static let canopySoft = dynamic(0xEFF6FF, 0x1E3A8A, la: 1.0, da: 0.35)
        public static let sky = dynamic(0x2563EB, 0x60A5FA)
        public static let ctaTop = dynamic(0x162032, 0x2563EB)
        public static let ctaBottom = dynamic(0x101725, 0x1D4ED8)
        public static let blueBorder = dynamic(0x2563EB, 0x60A5FA, la: 0.20, da: 0.28)
        public static let hold = dynamic(0xF59E0B, 0xFBBF24)
        public static let holdDeep = dynamic(0xB45309, 0xD97706)
        public static let cutaway = dynamic(0xEF4444, 0xF87171)
        public static let landed = dynamic(0x10B981, 0x34D399)
        public static let ink = dynamic(0x0F172A, 0xF8FAFC)
        public static let ink2 = dynamic(0x334155, 0xCBD5E1)
        public static let ink3 = dynamic(0x64748B, 0x94A3B8)
        public static let hairline = dynamic(0xE2E8F0, 0x1E293B)
        public static let hairlineStrong = dynamic(0xCBD5E1, 0x334155)
        public static let surface = dynamic(0xFFFFFF, 0x111827)
        public static let surfaceSunken = dynamic(0xFAFBFF, 0x0B1120)
        public static let materialTint = dynamic(0xFAFBFF, 0x0F172A, la: 0.82, da: 0.84)
        public static let stratos = Color(nsColor: NSColor(hex: 0x0B1120))
    }

    public enum Gradient {
        public static func colors(for s: BuddyState) -> [Color] {
            switch s {
            case .waiting, .paused: return [Palette.hold.opacity(0.9), Palette.hold, Palette.holdDeep]
            case .error: return [Palette.cutaway.opacity(0.9), Palette.cutaway, Palette.cutaway]
            case .done: return [Palette.landed, Palette.landed, Color(nsColor: NSColor(hex: 0x059669))]
            default: return [Palette.canopy, Palette.canopyHi]
            }
        }
        public static func body(for s: BuddyState) -> LinearGradient {
            LinearGradient(colors: colors(for: s), startPoint: .topLeading, endPoint: .bottomTrailing)
        }
        /// Sofia hero gradient: crisp ice-blue to soft royal wash.
        public static let altitude = LinearGradient(
            colors: [Color(nsColor: NSColor(hex: 0xEFF6FF)), Color(nsColor: NSColor(hex: 0xDBEAFE)), Color(nsColor: NSColor(hex: 0xBFDBFE))],
            startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    public enum Typography {
        public static var display: Font { font("PlusJakartaSans", size: 26, weight: .heavy) }
        public static var title: Font { font("PlusJakartaSans", size: 15, weight: .bold) }
        public static var headline: Font { font("PlusJakartaSans", size: 13, weight: .bold) }
        public static var body: Font { font("Inter", size: 13, weight: .regular) }
        public static var bubble: Font { font("Inter", size: 13.5, weight: .medium) }
        public static var label: Font { font("PlusJakartaSans", size: 12, weight: .semibold) }
        public static var callout: Font { font("Inter", size: 12, weight: .regular) }
        public static var caption: Font { font("Inter", size: 11, weight: .medium) }
        public static var sectionLabel: Font { font("JetBrainsMono", size: 10.5, weight: .bold, fallbackDesign: .monospaced) }
        public static var mono: Font { font("JetBrainsMono", size: 11, weight: .regular, fallbackDesign: .monospaced) }
        public static var monoStrong: Font { font("JetBrainsMono", size: 11, weight: .semibold, fallbackDesign: .monospaced) }
    }

    public enum Radius {
        public static let bubble: CGFloat = 16, popover: CGFloat = 20, window: CGFloat = 24, card: CGFloat = 16
        public static let field: CGFloat = 12, button: CGFloat = 12, segment: CGFloat = 10, keycap: CGFloat = 8
    }

    public enum Space {
        public static let s4: CGFloat = 4, s6: CGFloat = 6, s8: CGFloat = 8, s12: CGFloat = 12
        public static let s16: CGFloat = 16, s20: CGFloat = 20, s24: CGFloat = 24, s32: CGFloat = 32
        public static let popoverPadding: CGFloat = 14
    }

    public enum Motion {
        public static var reduce: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
        static func spring(_ r: Double, _ d: Double) -> Animation {
            reduce ? .easeOut(duration: 0.2) : .spring(response: r, dampingFraction: d)
        }
        public static var snappy: Animation { spring(0.28, 0.82) }
        public static var buddy: Animation { spring(0.42, 0.72) }
        public static var soft: Animation { spring(0.55, 0.90) }
        public static var pop: Animation { spring(0.32, 0.60) }
    }

    public enum Duration {
        public static let micro = 0.12, fast = 0.18, base = 0.24, slow = 0.40
    }

    public enum Buddy {
        public static let size: CGFloat = 28
        public static let tip = CGPoint(x: 3, y: 3)
        public static let tipToCenter = CGSize(width: 13, height: 13)
        public static let restOffset = CGSize(width: 24, height: 20)
        public static let breathPeriod: Double = 3.6
        public static func flightDuration(_ d: CGFloat) -> Double { min(max(Double(d) / 900, 0.55), 1.2) / speed.factor }

        /// How fast the companion glides to a target (Settings > Drawings).
        public enum Speed: String, CaseIterable, Sendable {
            case slow, normal, fast
            public var factor: Double { self == .slow ? 0.65 : self == .fast ? 1.6 : 1 }
        }
        nonisolated(unsafe) public static var speed: Speed = .normal
        public static func arcLift(_ d: CGFloat) -> CGFloat { min(d * 0.22, 110) }
        public static let trailSamples = 12
        public static let trailStep: Double = 0.022
        public static let maxTilt: Double = 40
        public static let pillGap: CGFloat = 22
    }

    public enum Accessibility {
        public static var increaseContrast: Bool { NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast }
        public static var reduceTransparency: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency }
    }
}

/// What the Drop shows. One mapping from protocol labels, in one place.
public enum BuddyState: String, CaseIterable, Sendable {
    case idle, listening, thinking, working, waiting, paused, error, done

    public init(label: String) {
        switch label {
        case "Listening": self = .listening
        case "Thinking": self = .thinking
        case "Working": self = .working
        case "Paused": self = .paused
        case "Waiting for you": self = .waiting
        default: self = .idle
        }
    }

    public var word: String {
        switch self {
        case .idle: return ""
        case .listening: return "Listening"
        case .thinking: return "Thinking"
        case .working: return "Working"
        case .waiting: return "Waiting for you"
        case .paused: return "Paused"
        case .error: return "Error"
        case .done: return "Done"
        }
    }

    public var dot: Color {
        switch self {
        case .waiting, .paused: return Theme.Palette.hold
        case .error: return Theme.Palette.cutaway
        case .done: return Theme.Palette.landed
        default: return Theme.Palette.canopy
        }
    }
}

extension NSColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
    }
}

/// Material that honours Reduce Transparency and Increase Contrast.
public struct FloatingSurface<S: Shape>: ViewModifier {
    let shape: S
    let material: Material
    public func body(content: Content) -> some View {
        let solid = Theme.Accessibility.reduceTransparency || Theme.Accessibility.increaseContrast
            || ProcessInfo.processInfo.environment["SOFIA_SOLID"] == "1"
        content
            .background {
                if solid {
                    shape.fill(Theme.Palette.surface)
                } else {
                    shape.fill(material).overlay(shape.fill(Theme.Palette.materialTint))
                }
            }
            .overlay(shape.stroke(Theme.Accessibility.increaseContrast ? Theme.Palette.ink.opacity(0.35) : Theme.Palette.hairline,
                                  lineWidth: Theme.Accessibility.increaseContrast ? 1 : 0.5))
            .shadow(color: .black.opacity(0.16), radius: 9, y: 6)
            .shadow(color: .black.opacity(0.10), radius: 1, y: 1)
    }
}

extension View {
    public func floatingSurface<S: Shape>(_ shape: S, material: Material = .ultraThinMaterial) -> some View {
        modifier(FloatingSurface(shape: shape, material: material))
    }
}

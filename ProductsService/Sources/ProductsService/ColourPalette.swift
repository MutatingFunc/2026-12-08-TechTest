import SwiftUI
import UIKit

struct SwatchSpec: Sendable {
    enum Tone: Sendable {
        case matched(offset: Double)
        case fixed(light: Double, dark: Double)
    }
    
    static let lightModeLightness = 0.64
    static let darkModeLightness = 0.74
    static let maximumLightnessOffset = 0.24
    static let chromaCap = 0.16
    static let marlChromaFactor = 0.55
    static let marlLightnessLift = 0.05
    
    var hue: Double
    var chroma: Double
    var tone: Tone
    
    var marl: SwatchSpec {
        let lifted: Tone = switch tone {
        case .matched(let offset): .matched(offset: offset + Self.marlLightnessLift)
        case .fixed(let light, let dark): .fixed(light: light + Self.marlLightnessLift, dark: dark + Self.marlLightnessLift)
        }
        return SwatchSpec(hue: hue, chroma: chroma * Self.marlChromaFactor, tone: lifted)
    }
    
    func oklch(isDark: Bool) -> OKLCH {
        let lightness = switch tone {
        case .matched(let offset):
            (isDark ? Self.darkModeLightness : Self.lightModeLightness)
                + min(max(offset, -Self.maximumLightnessOffset), Self.maximumLightnessOffset)
        case .fixed(let light, let dark):
            isDark ? dark : light
        }
        return OKLCH(lightness: lightness, chroma: min(chroma, Self.chromaCap), hue: hue)
    }
}

enum ColourPalette {
    private static let blackCamoPrint = SwatchSpec(hue: 130, chroma: 0.03, tone: .fixed(light: 0.30, dark: 0.42))
    private static let charcoal = SwatchSpec(hue: 260, chroma: 0.006, tone: .fixed(light: 0.40, dark: 0.52))
    private static let burgundy = SwatchSpec(hue: 15, chroma: 0.12, tone: .matched(offset: -0.20))
    private static let apricotOrange = SwatchSpec(hue: 62, chroma: 0.12, tone: .matched(offset: 0.08))
    private static let atlasBlue = SwatchSpec(hue: 248, chroma: 0.12, tone: .matched(offset: -0.08))
    private static let earlBlue = SwatchSpec(hue: 268, chroma: 0.14, tone: .matched(offset: -0.14))
    private static let tahoeTeal = SwatchSpec(hue: 205, chroma: 0.10, tone: .matched(offset: -0.02))
    
    static let specs: [String: SwatchSpec] = [
        "black": SwatchSpec(hue: 0, chroma: 0, tone: .fixed(light: 0.22, dark: 0.34)),
        "black camo print": blackCamoPrint,
        "white": SwatchSpec(hue: 0, chroma: 0, tone: .fixed(light: 0.97, dark: 0.92)),
        "grey": SwatchSpec(hue: 0, chroma: 0, tone: .matched(offset: 0)),
        "charcoal": charcoal,
        "charcoal grey": SwatchSpec(hue: 260, chroma: 0.01, tone: .fixed(light: 0.50, dark: 0.61)),
        "charcoal marl": charcoal.marl,
        "red": SwatchSpec(hue: 27, chroma: 0.16, tone: .matched(offset: 0)),
        "burgundy": burgundy,
        "burgundy marl": burgundy.marl,
        "cherry brown": SwatchSpec(hue: 32, chroma: 0.09, tone: .matched(offset: -0.14)),
        "brown": SwatchSpec(hue: 55, chroma: 0.08, tone: .matched(offset: -0.10)),
        "biscotti brown": SwatchSpec(hue: 72, chroma: 0.06, tone: .matched(offset: 0.06)),
        "orange": SwatchSpec(hue: 50, chroma: 0.16, tone: .matched(offset: 0.04)),
        "apricot orange": apricotOrange,
        "apricot orange marl": apricotOrange.marl,
        "earth orange": SwatchSpec(hue: 45, chroma: 0.12, tone: .matched(offset: -0.06)),
        "yellow": SwatchSpec(hue: 100, chroma: 0.16, tone: .matched(offset: 0.14)),
        "firefly yellow": SwatchSpec(hue: 112, chroma: 0.16, tone: .matched(offset: 0.18)),
        "fluo": SwatchSpec(hue: 125, chroma: 0.16, tone: .matched(offset: 0.22)),
        "green": SwatchSpec(hue: 145, chroma: 0.16, tone: .matched(offset: 0)),
        "light green": SwatchSpec(hue: 148, chroma: 0.11, tone: .matched(offset: 0.13)),
        "green juice": SwatchSpec(hue: 130, chroma: 0.16, tone: .matched(offset: 0.07)),
        "griffin green": SwatchSpec(hue: 128, chroma: 0.07, tone: .matched(offset: -0.10)),
        "obsidian green": SwatchSpec(hue: 165, chroma: 0.05, tone: .matched(offset: -0.22)),
        "teal": SwatchSpec(hue: 190, chroma: 0.11, tone: .matched(offset: -0.04)),
        "fauna teal": SwatchSpec(hue: 198, chroma: 0.09, tone: .matched(offset: -0.12)),
        "tahoe teal marl": tahoeTeal.marl,
        "light blue": SwatchSpec(hue: 232, chroma: 0.08, tone: .matched(offset: 0.14)),
        "blue": SwatchSpec(hue: 260, chroma: 0.16, tone: .matched(offset: -0.04)),
        "court blue": SwatchSpec(hue: 252, chroma: 0.14, tone: .matched(offset: 0)),
        "moonstone blue": SwatchSpec(hue: 240, chroma: 0.05, tone: .matched(offset: 0.06)),
        "atlas blue marl": atlasBlue.marl,
        "earl blue marl": earlBlue.marl,
        "navy": SwatchSpec(hue: 266, chroma: 0.10, tone: .matched(offset: -0.24)),
        "purple": SwatchSpec(hue: 305, chroma: 0.15, tone: .matched(offset: -0.04)),
        "pink": SwatchSpec(hue: 355, chroma: 0.14, tone: .matched(offset: 0.06)),
        "rose pink": SwatchSpec(hue: 12, chroma: 0.11, tone: .matched(offset: 0.08)),
        "paige pink": SwatchSpec(hue: 0, chroma: 0.07, tone: .matched(offset: 0.12)),
        "polka pink": SwatchSpec(hue: 345, chroma: 0.16, tone: .matched(offset: 0.02)),
        "light pink print": SwatchSpec(hue: 355, chroma: 0.06, tone: .matched(offset: 0.18)),
    ]
    
    static let colours: [String: Color] = specs.mapValues(makeColour)
    
    static func colour(forPart part: String) -> Color? {
        colours[key(for: part)]
    }
    
    static func key(for part: String) -> String {
        part.trimmingCharacters(in: .whitespaces).lowercased()
    }
    
    private static func makeColour(_ spec: SwatchSpec) -> Color {
        let light = UIColor(spec.oklch(isDark: false).gamutClampedLinearSRGB)
        let dark = UIColor(spec.oklch(isDark: true).gamutClampedLinearSRGB)
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? dark : light })
    }
}

private extension UIColor {
    convenience init(_ linear: LinearRGB) {
        self.init(red: linear.red.gammaEncoded, green: linear.green.gammaEncoded, blue: linear.blue.gammaEncoded, alpha: 1)
    }
}

private extension Double {
    var gammaEncoded: Double {
        self <= 0.0031308 ? 12.92 * self : 1.055 * pow(self, 1 / 2.4) - 0.055
    }
}

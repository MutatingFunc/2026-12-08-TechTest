import Foundation

struct LinearRGB: Equatable, Sendable {
    var red: Double
    var green: Double
    var blue: Double
}

struct OKLCH: Equatable, Sendable {
    private static let gamutTolerance = 1e-6
    private static let bisectionSteps = 24
    
    var lightness: Double
    var chroma: Double
    var hue: Double
    
    var linearSRGB: LinearRGB? {
        let radians = hue * .pi / 180
        let a = chroma * cos(radians)
        let b = chroma * sin(radians)
        let l = pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3)
        let m = pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3)
        let s = pow(lightness - 0.0894841775 * a - 1.2914855480 * b, 3)
        let rgb = LinearRGB(
            red: 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
            green: -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
            blue: -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
        )
        let range = -Self.gamutTolerance...(1 + Self.gamutTolerance)
        guard [rgb.red, rgb.green, rgb.blue].allSatisfy(range.contains) else { return nil }
        return LinearRGB(red: rgb.red.clamped, green: rgb.green.clamped, blue: rgb.blue.clamped)
    }
    
    var gamutClampedLinearSRGB: LinearRGB {
        if let linearSRGB { return linearSRGB }
        var low = 0.0
        var high = chroma
        for _ in 0..<Self.bisectionSteps {
            let mid = (low + high) / 2
            if OKLCH(lightness: lightness, chroma: mid, hue: hue).linearSRGB != nil {
                low = mid
            } else {
                high = mid
            }
        }
        let grey = pow(lightness.clamped, 3)
        let achromatic = LinearRGB(red: grey, green: grey, blue: grey)
        return OKLCH(lightness: lightness, chroma: low, hue: hue).linearSRGB ?? achromatic
    }
}

private extension Double {
    var clamped: Double { Swift.min(Swift.max(self, 0), 1) }
}

@testable import ProductsService
import Testing

struct OKLCHTests {
    @Test(arguments: [
        (OKLCH(lightness: 1, chroma: 0, hue: 0), LinearRGB(red: 1, green: 1, blue: 1)),
        (OKLCH(lightness: 0, chroma: 0, hue: 0), LinearRGB(red: 0, green: 0, blue: 0)),
    ])
    func convertsAchromaticExtremes(colour: OKLCH, expected: LinearRGB) throws {
        let rgb = try #require(colour.linearSRGB)
        
        #expect(abs(rgb.red - expected.red) < 0.0001)
        #expect(abs(rgb.green - expected.green) < 0.0001)
        #expect(abs(rgb.blue - expected.blue) < 0.0001)
    }
    
    @Test func reportsOutOfGamutColoursAsNil() {
        #expect(OKLCH(lightness: 0.64, chroma: 0.4, hue: 264).linearSRGB == nil)
    }
    
    @Test(arguments: Array(stride(from: 0.0, to: 360.0, by: 30.0)))
    func clampsChromaIntoGamutWithoutClippingChannels(hue: Double) {
        let rgb = OKLCH(lightness: 0.64, chroma: 0.4, hue: hue).gamutClampedLinearSRGB
        
        #expect([rgb.red, rgb.green, rgb.blue].allSatisfy { (0...1).contains($0) })
    }
    
    @Test func keepsInGamutColoursUnchanged() throws {
        let colour = OKLCH(lightness: 0.64, chroma: 0.05, hue: 29)
        
        #expect(colour.gamutClampedLinearSRGB == (try #require(colour.linearSRGB)))
    }
}

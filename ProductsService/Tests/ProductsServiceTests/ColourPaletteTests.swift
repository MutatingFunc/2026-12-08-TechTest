@testable import ProductsService
import ProductsServiceFixtures
import ProductsServiceMocks
import SwiftUI
import Testing

struct ColourPaletteTests {
    private static func environment(_ colorScheme: ColorScheme) -> EnvironmentValues {
        var environment = EnvironmentValues()
        environment.colorScheme = colorScheme
        return environment
    }

    @Test func hasAnEntryForEveryColourPartInTheFixture() async throws {
        let products = try await MockProductsService.fixture.fetchProducts()
        let parts = Set(products.compactMap(\.colourName).flatMap(ColourParser.parts(in:)))

        #expect(parts.count == 40)
        for part in parts {
            #expect(ColourPalette.colour(forPart: part) != nil, "Missing palette entry for \(part)")
        }
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func resolvesEveryEntryToADistinctColour(colorScheme: ColorScheme) {
        let environment = Self.environment(colorScheme)
        let resolved = ColourPalette.colours.values.map { $0.resolve(in: environment) }

        #expect(Set(resolved).count == ColourPalette.colours.count)
    }

    @Test(arguments: ColourPalette.colours.keys.sorted())
    func variesBetweenLightAndDarkAppearances(name: String) throws {
        let colour = try #require(ColourPalette.colours[name])

        #expect(colour.resolve(in: Self.environment(.light)) != colour.resolve(in: Self.environment(.dark)))
    }

    @Test(arguments: ["Moonstone Blue", "moonstone blue", "MOONSTONE BLUE", " Moonstone Blue "])
    func looksUpPartsCaseInsensitively(part: String) {
        #expect(ColourPalette.colour(forPart: part) == ColourPalette.colours["moonstone blue"])
    }

    @Test func distinguishesFullNamesSharingABaseWord() {
        #expect(ColourPalette.colour(forPart: "Moonstone Blue") != ColourPalette.colour(forPart: "Court Blue"))
        #expect(ColourPalette.colour(forPart: "Charcoal Grey") != ColourPalette.colour(forPart: "Grey"))
        #expect(ColourPalette.colour(forPart: "Apricot Orange Marl") != ColourPalette.colour(forPart: "Apricot Orange"))
    }

    @Test func hasNoEntryForUnknownParts() {
        #expect(ColourPalette.colour(forPart: "Mystery Blue") == nil)
    }
}

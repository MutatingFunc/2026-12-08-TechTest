@testable import ProductsService
import SwiftUI
import Testing

struct ColourParserTests {
    @Test(arguments: [
        ("Apricot Orange Marl", ["orange"]),
        ("Apricot Orange", ["orange"]),
        ("Atlas Blue Marl", ["blue"]),
        ("Biscotti Brown", ["brown"]),
        ("Black Camo Print", ["black"]),
        ("Black", ["black"]),
        ("Black/Fluo", ["black", "fluo"]),
        ("Black/Grey", ["black", "grey"]),
        ("Burgundy Marl", ["burgundy"]),
        ("Burgundy", ["burgundy"]),
        ("Charcoal Grey", ["grey"]),
        ("Charcoal Marl", ["charcoal"]),
        ("Chevron | Blue", ["blue"]),
        ("Chevron | Charcoal", ["charcoal"]),
        ("Chevron | Pink", ["pink"]),
        ("Court Blue", ["blue"]),
        ("Court Blue/Moonstone Blue/White", ["blue", "blue", "white"]),
        ("Earl Blue Marl", ["blue"]),
        ("Earth Orange", ["orange"]),
        ("Fauna Teal", ["teal"]),
        ("Green Juice", ["green"]),
        ("Green", ["green"]),
        ("Green/Light Green", ["green", "green"]),
        ("Grey", ["grey"]),
        ("Hybrid | Firefly Yellow", ["yellow"]),
        ("Light Pink Print", ["pink"]),
        ("Moonstone Blue", ["blue"]),
        ("Navy", ["navy"]),
        ("Obsidian Green", ["green"]),
        ("Orange", ["orange"]),
        ("Paige Pink", ["pink"]),
        ("Pink/Red", ["pink", "red"]),
        ("Polka Pink", ["pink"]),
        ("Purple", ["purple"]),
        ("Rose Pink/Light Blue", ["pink", "blue"]),
        ("Savanna | Black", ["black"]),
        ("Savanna | Cherry Brown", ["brown"]),
        ("Savanna | Green", ["green"]),
        ("Savanna | Griffin Green", ["green"]),
        ("Savanna | Navy", ["navy"]),
        ("Savanna | Yellow", ["yellow"]),
        ("Tahoe Teal Marl", ["teal"]),
        ("Teal", ["teal"]),
        ("Wavy | Blue", ["blue"]),
        ("Wavy | Charcoal", ["charcoal"]),
        ("Wavy | Pink", ["pink"]),
        ("White", ["white"]),
        ("Yellow", ["yellow"]),
    ])
    func findsBaseColoursInPayloadNames(name: String, expected: [String]) {
        #expect(ColourParser.baseColourNames(in: name) == expected)
    }
    
    @Test(arguments: ["", "Mystery", "Savanna |", "Gray"])
    func findsNoBaseColourInUnknownNames(name: String) {
        #expect(ColourParser.baseColourNames(in: name).isEmpty)
    }
    
    @Test func mapsBaseColourNamesToPaletteColours() {
        #expect(ColourParser.colours(in: "Black/Grey") == [.black, .gray])
    }
    
    @Test func ignoresCase() {
        #expect(ColourParser.baseColourNames(in: "NAVY") == ["navy"])
    }
}

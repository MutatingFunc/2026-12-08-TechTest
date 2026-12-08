import SwiftUI

enum ColourParser {
    static let palette: [String: Color] = [
        "black": .black,
        "white": .white,
        "grey": .gray,
        "charcoal": Color(white: 0.25),
        "navy": Color(red: 0.0, green: 0.0, blue: 0.5),
        "blue": .blue,
        "teal": .teal,
        "green": .green,
        "yellow": .yellow,
        "orange": .orange,
        "pink": .pink,
        "red": .red,
        "purple": .purple,
        "burgundy": Color(red: 0.5, green: 0.0, blue: 0.13),
        "brown": .brown,
        "fluo": Color(red: 0.8, green: 1.0, blue: 0.0),
    ]
    
    static func colours(in name: String) -> [Color] {
        baseColourNames(in: name).compactMap { palette[$0] }
    }
    
    static func baseColourNames(in name: String) -> [String] {
        let colourPart = name.split(separator: "|", maxSplits: 1, omittingEmptySubsequences: false).last ?? ""
        return colourPart.split(separator: "/").compactMap { component in
            component
                .split(whereSeparator: \.isWhitespace)
                .reversed()
                .lazy
                .map { $0.lowercased() }
                .first { palette[$0] != nil }
        }
    }
}

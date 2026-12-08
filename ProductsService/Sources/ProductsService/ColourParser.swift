import SwiftUI

enum ColourParser {
    static let baseColourWords: Set<String> = [
        "black", "white", "grey", "charcoal", "navy", "blue", "teal", "green",
        "yellow", "orange", "pink", "red", "purple", "burgundy", "brown", "fluo",
    ]
    
    static func colours(in name: String) -> [Color] {
        parts(in: name).compactMap { part in
            ColourPalette.colour(forPart: part)
                ?? baseColourName(in: part).flatMap(ColourPalette.colour(forPart:))
        }
    }
    
    static func parts(in name: String) -> [String] {
        let colourPart = name.split(separator: "|", maxSplits: 1, omittingEmptySubsequences: false).last ?? ""
        return colourPart
            .split(separator: "/")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
    
    static func baseColourNames(in name: String) -> [String] {
        parts(in: name).compactMap(baseColourName(in:))
    }
    
    private static func baseColourName(in part: String) -> String? {
        part
            .split(whereSeparator: \.isWhitespace)
            .reversed()
            .lazy
            .map { $0.lowercased() }
            .first { baseColourWords.contains($0) }
    }
}

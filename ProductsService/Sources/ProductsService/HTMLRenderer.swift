import Foundation

enum HTMLRenderer {
    static func render(_ html: String) -> AttributedString {
        var renderer = Renderer()
        var remainder = html[...]
        while let tagStart = remainder.firstIndex(of: "<") {
            guard let tagEnd = remainder[tagStart...].firstIndex(of: ">") else { break }
            renderer.appendText(remainder[..<tagStart])
            renderer.handleTag(remainder[remainder.index(after: tagStart)..<tagEnd])
            remainder = remainder[remainder.index(after: tagEnd)...]
        }
        renderer.appendText(remainder)
        return renderer.output
    }
}

private struct Renderer {
    private static let maximumConsecutiveBreaks = 2
    private static let entities: [String: String] = [
        "amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": "\u{00A0}",
    ]
    
    var output = AttributedString()
    private var pendingBreaks = 0
    private var pendingSpace: AttributeContainer?
    private var strongDepth = 0
    private var links: [URL?] = []
    
    private var attributes: AttributeContainer {
        var container = AttributeContainer()
        if strongDepth > 0 {
            container.inlinePresentationIntent = .stronglyEmphasized
        }
        if let link = links.last ?? nil {
            container.link = link
        }
        return container
    }
    
    mutating func handleTag(_ content: Substring) {
        let isClosing = content.hasPrefix("/")
        let name = content
            .drop { $0 == "/" }
            .prefix { $0.isLetter || $0.isNumber }
            .lowercased()
            
        switch (name, isClosing) {
        case ("p", _):
            pendingBreaks = max(pendingBreaks, Self.maximumConsecutiveBreaks)
        case ("br", _):
            pendingBreaks = min(pendingBreaks + 1, Self.maximumConsecutiveBreaks)
        case ("strong", false), ("b", false):
            strongDepth += 1
        case ("strong", true), ("b", true):
            strongDepth = max(strongDepth - 1, 0)
        case ("a", false):
            links.append(Self.href(in: content))
        case ("a", true):
            _ = links.popLast()
        case _:
            break
        }
    }
    
    mutating func appendText(_ raw: Substring) {
        for character in Self.decodingEntities(in: raw) {
            if character.isWhitespace {
                if pendingSpace == nil {
                    pendingSpace = attributes
                }
                continue
            }
            if !output.characters.isEmpty {
                if pendingBreaks > 0 {
                    output += AttributedString(String(repeating: "\n", count: pendingBreaks))
                } else if let pendingSpace {
                    output += AttributedString(" ", attributes: pendingSpace)
                }
            }
            pendingBreaks = 0
            pendingSpace = nil
            output += AttributedString(String(character), attributes: attributes)
        }
    }
    
    private static func href(in tag: Substring) -> URL? {
        guard let match = tag.firstMatch(of: /href\s*=\s*["']([^"']*)["']/.ignoresCase()) else { return nil }
        return URL(string: String(match.1))
    }
    
    private static func decodingEntities(in text: Substring) -> String {
        var result = ""
        var remainder = text
        while let ampersand = remainder.firstIndex(of: "&") {
            result += remainder[..<ampersand]
            let afterAmpersand = remainder[remainder.index(after: ampersand)...]
            if let semicolon = afterAmpersand.prefix(10).firstIndex(of: ";"),
               let decoded = decode(entity: afterAmpersand[..<semicolon]) {
                result += decoded
                remainder = afterAmpersand[afterAmpersand.index(after: semicolon)...]
            } else {
                result += "&"
                remainder = afterAmpersand
            }
        }
        return result + remainder
    }
    
    private static func decode(entity: Substring) -> String? {
        if entity.hasPrefix("#") {
            let number = entity.dropFirst()
            let scalarValue = number.first.map { $0 == "x" || $0 == "X" } == true
                ? UInt32(number.dropFirst(), radix: 16)
                : UInt32(number)
            return scalarValue.flatMap(Unicode.Scalar.init).map { String(Character($0)) }
        }
        return entities[entity.lowercased()]
    }
}

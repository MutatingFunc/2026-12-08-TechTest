import Foundation
import ProductsServiceInterface

struct SuggestionScorer {
    static let metadataWeight = 0.5
    static let titleWeight = 0.3
    static let descriptionWeight = 0.2
    static let minimumTokenLength = 2
    static let stopWords: Set<String> = [
        "a", "about", "after", "all", "also", "an", "and", "any", "are", "as", "at", "be", "been", "but", "by",
        "can", "do", "for", "from", "get", "has", "have", "how", "in", "into", "is", "it", "its", "just", "ll",
        "more", "most", "no", "not", "of", "on", "or", "our", "out", "re", "so", "than", "that", "the", "their",
        "them", "then", "there", "these", "they", "this", "those", "through", "to", "up", "us", "ve", "was", "we",
        "were", "what", "when", "where", "which", "while", "who", "will", "with", "you", "your",
    ]
    
    private let metadata: FeatureSpace
    private let titles: FeatureSpace
    private let descriptions: FeatureSpace
    
    init(corpus: [Product], purchases: [Product]) {
        metadata = FeatureSpace(corpus: corpus.map(Self.metadataTerms), profile: purchases.map(Self.metadataTerms))
        titles = FeatureSpace(corpus: corpus.map(Self.titleTerms), profile: purchases.map(Self.titleTerms))
        descriptions = FeatureSpace(corpus: corpus.map(Self.descriptionTerms), profile: purchases.map(Self.descriptionTerms))
    }
    
    func score(_ product: Product) -> Double {
        Self.metadataWeight * metadata.similarity(to: Self.metadataTerms(product))
            + Self.titleWeight * titles.similarity(to: Self.titleTerms(product))
            + Self.descriptionWeight * descriptions.similarity(to: Self.descriptionTerms(product))
    }
    
    func ranked(_ candidates: [Product]) -> [Product] {
        candidates
            .map { (product: $0, score: score($0)) }
            .sorted { $0.score != $1.score ? $0.score > $1.score : $0.product.id < $1.product.id }
            .map(\.product)
    }
    
    static func tokens(in text: String) -> [String] {
        text.lowercased()
            .split { !$0.isLetter && !$0.isNumber }
            .map(String.init)
            .filter { $0.count >= minimumTokenLength && !stopWords.contains($0) }
    }
    
    private static func metadataTerms(_ product: Product) -> [String] {
        [product.type.map { "type:\($0.lowercased())" }, product.fit.map { "fit:\($0.lowercased())" }].compactMap(\.self)
            + product.gender.map { "gender:\($0.lowercased())" }
            + product.labels.map { "label:\($0.rawValue)" }
            + product.baseColourNames.map { "colour:\($0)" }
    }
    
    private static func titleTerms(_ product: Product) -> [String] {
        tokens(in: product.title)
    }
    
    private static func descriptionTerms(_ product: Product) -> [String] {
        tokens(in: product.description.map { String($0.characters) } ?? "")
    }
}

private struct FeatureSpace {
    private let inverseDocumentFrequencies: [String: Double]
    private let unseenTermWeight: Double
    private let profile: [String: Double]
    
    init(corpus: [[String]], profile documents: [[String]]) {
        let documentCount = Double(corpus.count + 1)
        var documentFrequencies: [String: Int] = [:]
        for terms in corpus {
            for term in Set(terms) {
                documentFrequencies[term, default: 0] += 1
            }
        }
        let inverseDocumentFrequencies = documentFrequencies.mapValues { log(documentCount / Double($0 + 1)) }
        let unseenTermWeight = log(documentCount)
        self.inverseDocumentFrequencies = inverseDocumentFrequencies
        self.unseenTermWeight = unseenTermWeight
        profile = Self.weighted(
            Self.termCounts(documents.flatMap(\.self)),
            inverseDocumentFrequencies: inverseDocumentFrequencies,
            unseenTermWeight: unseenTermWeight
        )
    }
    
    func similarity(to terms: [String]) -> Double {
        let vector = Self.weighted(
            Self.termCounts(terms),
            inverseDocumentFrequencies: inverseDocumentFrequencies,
            unseenTermWeight: unseenTermWeight
        )
        return Self.cosine(profile, vector)
    }
    
    private static func termCounts(_ terms: [String]) -> [String: Double] {
        terms.reduce(into: [:]) { $0[$1, default: 0] += 1 }
    }
    
    private static func weighted(
        _ counts: [String: Double],
        inverseDocumentFrequencies: [String: Double],
        unseenTermWeight: Double
    ) -> [String: Double] {
        counts.reduce(into: [:]) { result, entry in
            result[entry.key] = entry.value * (inverseDocumentFrequencies[entry.key] ?? unseenTermWeight)
        }
    }
    
    private static func cosine(_ lhs: [String: Double], _ rhs: [String: Double]) -> Double {
        let dot = lhs.keys.sorted().reduce(0) { $0 + (lhs[$1] ?? 0) * (rhs[$1] ?? 0) }
        let lhsNorm = norm(lhs)
        let rhsNorm = norm(rhs)
        guard lhsNorm > 0, rhsNorm > 0 else { return 0 }
        return dot / (lhsNorm * rhsNorm)
    }
    
    private static func norm(_ vector: [String: Double]) -> Double {
        sqrt(vector.keys.sorted().reduce(0) { $0 + pow(vector[$1] ?? 0, 2) })
    }
}

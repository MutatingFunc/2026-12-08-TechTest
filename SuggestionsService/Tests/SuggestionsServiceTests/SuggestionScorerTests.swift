import Foundation
import ProductsServiceInterface
@testable import SuggestionsService
import Testing

struct SuggestionScorerTests {
    private static let purchase = Product(
        id: 1,
        title: "Alpha Beta",
        description: AttributedString("Gamma delta"),
        type: "Hoodie",
        isInStock: true
    )
    private static let metadataMatch = Product(id: 2, title: "Zeta", description: AttributedString("Eta"), type: "Hoodie", isInStock: true)
    private static let titleMatch = Product(id: 3, title: "Alpha Beta", description: AttributedString("Theta"), type: "Shorts", isInStock: true)
    private static let descriptionMatch = Product(id: 4, title: "Iota", description: AttributedString("Gamma delta"), type: "Socks", isInStock: true)
    private static let unrelated = Product(id: 5, title: "Kappa", description: AttributedString("Lambda"), type: "Bag", isInStock: true)
    private static let corpus = [purchase, metadataMatch, titleMatch, descriptionMatch, unrelated]

    @Test func weightsSumToOne() {
        let total = SuggestionScorer.metadataWeight + SuggestionScorer.titleWeight + SuggestionScorer.descriptionWeight

        #expect(abs(total - 1) < 1e-9)
    }

    @Test func scoresAProductIdenticalToThePurchasesAtOne() {
        var twin = Self.purchase
        twin.id = 6
        let scorer = SuggestionScorer(corpus: Self.corpus + [twin], purchases: [Self.purchase])

        #expect(abs(scorer.score(twin) - 1) < 1e-9)
    }

    @Test(arguments: [
        (metadataMatch, SuggestionScorer.metadataWeight),
        (titleMatch, SuggestionScorer.titleWeight),
        (descriptionMatch, SuggestionScorer.descriptionWeight),
        (unrelated, 0.0),
    ] as [(Product, Double)])
    func weightsEachFeature(candidate: Product, expected: Double) {
        let scorer = SuggestionScorer(corpus: Self.corpus, purchases: [Self.purchase])

        #expect(abs(scorer.score(candidate) - expected) < 1e-9)
    }

    @Test func ignoresTermsSharedByTheWholeCorpus() {
        let purchase = Product(id: 1, title: "Leggings", type: "Leggings", isInStock: true, gender: ["f"])
        let candidate = Product(id: 2, title: "Leggings", type: "Leggings", isInStock: true, gender: ["f"])
        let scorer = SuggestionScorer(corpus: [purchase, candidate], purchases: [purchase])

        #expect(scorer.score(candidate) == 0)
    }

    @Test func matchesOnMetadataTags() {
        let purchase = Product(id: 1, title: "One", baseColourNames: ["blue"], fit: "Slim", isInStock: true, labels: [.new], gender: ["f"])
        let sharesTags = Product(id: 2, title: "Two", baseColourNames: ["blue"], fit: "Slim", isInStock: true, labels: [.new], gender: ["f"])
        let sharesNothing = Product(id: 3, title: "Three", baseColourNames: ["red"], fit: "Oversized", isInStock: true, gender: ["m"])
        let scorer = SuggestionScorer(corpus: [purchase, sharesTags, sharesNothing], purchases: [purchase])

        #expect(scorer.score(sharesTags) > scorer.score(sharesNothing))
        #expect(scorer.score(sharesNothing) == 0)
    }

    @Test func scoresNothingWithoutPurchases() {
        let scorer = SuggestionScorer(corpus: Self.corpus, purchases: [])

        #expect(Self.corpus.allSatisfy { scorer.score($0) == 0 })
    }

    @Test func ranksByScoreThenID() {
        let scorer = SuggestionScorer(corpus: Self.corpus, purchases: [Self.purchase])

        let ranked = scorer.ranked([Self.unrelated, Self.descriptionMatch, Self.titleMatch, Self.metadataMatch])

        #expect(ranked.map(\.id) == [2, 3, 4, 5])
    }

    @Test func breaksScoreTiesByID() {
        let first = Product(id: 10, title: "Kappa", isInStock: true)
        let second = Product(id: 20, title: "Kappa", isInStock: true)
        let scorer = SuggestionScorer(corpus: Self.corpus, purchases: [Self.purchase])

        #expect(scorer.ranked([second, first]).map(\.id) == [10, 20])
    }

    @Test(arguments: [
        ("Speed Leggings", ["speed", "leggings"]),
        ("KK Fit 7/8 Leggings", ["kk", "fit", "leggings"]),
        ("The best of you'll ever own, and it's yours", ["best", "ever", "own", "yours"]),
        ("SQUAT-PROOF fabric!", ["squat", "proof", "fabric"]),
        ("", []),
    ])
    func tokenisesTextWithoutStopWords(text: String, expected: [String]) {
        #expect(SuggestionScorer.tokens(in: text) == expected)
    }
}

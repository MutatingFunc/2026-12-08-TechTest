import Foundation
import SharedMocks

final class RepositoryTestStub: StubURLProtocol {
    static let fullProductURL = URL(string: "https://repository.test/full-product")!
    static let minimalProductURL = URL(string: "https://repository.test/minimal-product")!
    static let wronglyTypedFieldsURL = URL(string: "https://repository.test/wrongly-typed-fields")!
    static let invalidImagesURL = URL(string: "https://repository.test/invalid-images")!
    static let missingRequiredFieldsURL = URL(string: "https://repository.test/missing-required-fields")!
    static let serverErrorURL = URL(string: "https://repository.test/server-error")!
    static let undecodableURL = URL(string: "https://repository.test/undecodable")!
    static let offlineURL = URL(string: "https://repository.test/offline")!
    
    private static let responses: [URL: StubResponse] = [
        fullProductURL: json(#"""
            {"hits": [{
                "id": 1,
                "title": "Speed Leggings",
                "description": "<p>Run with it</p>",
                "type": "Womens Leggings",
                "colour": "Navy",
                "fit": "Slim",
                "price": 50,
                "inStock": true,
                "labels": ["going-fast", "unannounced-label"],
                "gender": ["f", "m"],
                "featuredMedia": {"src": "https://cdn.test/featured.jpg", "created_at": "2022-04-06T15:19:54+01:00", "alt": " Model wearing navy leggings "},
                "media": [{"src": "https://cdn.test/featured.jpg", "alt": "Model wearing navy leggings"}, {"src": "https://cdn.test/back.jpg", "alt": "   "}],
                "availableSizes": [{"size": "xs", "inStock": true}, {"size": "s", "inStock": false}]
            }]}
            """#),
        minimalProductURL: json(#"""
            {"hits": [{"id": 2, "title": "Crew Socks", "inStock": false}]}
            """#),
        wronglyTypedFieldsURL: json(#"""
            {"hits": [{
                "id": 3,
                "title": "Hoodie",
                "inStock": true,
                "description": 42,
                "colour": 5,
                "price": "50",
                "labels": [1, 2],
                "gender": "f",
                "featuredMedia": "not an object",
                "media": "not an array",
                "availableSizes": [{"size": "m", "inStock": true}, {"size": 7}]
            }]}
            """#),
        invalidImagesURL: json(#"""
            {"hits": [{
                "id": 4,
                "title": "Shorts",
                "inStock": true,
                "featuredMedia": {"src": "not a url", "created_at": "yesterday"},
                "media": [{"src": ""}, {"src": null}, {"src": "ftp://cdn.test/file.jpg"}, {"src": "http://cdn.test/plain.jpg", "alt": 5}, {"src": "https://cdn.test/valid.jpg", "alt": ""}]
            }]}
            """#),
        missingRequiredFieldsURL: json(#"""
            {"hits": [
                {"id": 5, "title": "Valid", "inStock": true},
                {"id": 6, "inStock": true},
                {"title": "Missing id", "inStock": true},
                {"id": 8, "title": "Missing stock flag"}
            ]}
            """#),
        serverErrorURL: StubResponse(statusCode: 500) { Data() },
        undecodableURL: json("not json"),
        offlineURL: StubResponse { throw URLError(.notConnectedToInternet) },
    ]
    
    override class func stub(for url: URL) -> StubResponse? {
        responses[url]
    }
    
    private static func json(_ string: String) -> StubResponse {
        StubResponse { Data(string.utf8) }
    }
}

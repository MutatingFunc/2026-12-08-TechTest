import Foundation
import OSLog
import ProductsRepositoryInterface

public struct ProductsRepositoryImplementation: ProductsRepository {
    private static let logger = Logger(subsystem: "ProductsRepository", category: "Decoding")
    
    private let session: URLSession
    private let url: URL
    
    public init(session: URLSession, url: URL = ProductsEndpoint.url) {
        self.session = session
        self.url = url
    }
    
    public func fetchProducts() async throws(ProductsRepositoryError) -> [ProductResponse] {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch let error as URLError {
            throw .transport(error)
        } catch {
            throw .transport(URLError(.unknown))
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw .invalidResponse
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw .unexpectedStatusCode(httpResponse.statusCode)
        }
        
        let decoded: ProductsResponseDTO
        do {
            decoded = try JSONDecoder().decode(ProductsResponseDTO.self, from: data)
        } catch {
            throw .malformedPayload
        }
        
        return decoded.hits.compactMap { hit in
            switch hit.result {
            case .success(let product):
                return ProductResponse(product)
            case .failure(let error):
                Self.logger.error("Dropped product missing a required field: \(String(describing: error))")
                return nil
            }
        }
    }
}

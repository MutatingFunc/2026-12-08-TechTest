import Foundation
import OSLog
import ProductsRepositoryInterface

public actor ProductsRepositoryImplementation: ProductsRepository {
    public static let cacheLifetime: TimeInterval = 5 * 60
    
    private static let logger = Logger(subsystem: "ProductsRepository", category: "Decoding")
    
    private let session: URLSession
    private let url: URL
    private let store: ProductsStore
    private let now: @Sendable () -> Date
    private var hasFetchedSinceLaunch = false
    
    public init(
        session: URLSession,
        url: URL = ProductsEndpoint.url,
        store: ProductsStore,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.session = session
        self.url = url
        self.store = store
        self.now = now
    }
    
    public func fetchProducts(forceRefresh: Bool) async throws(ProductsRepositoryError) -> ProductsSnapshot {
        let cached = await loadCache()
        if !forceRefresh, hasFetchedSinceLaunch, let cached, now().timeIntervalSince(cached.fetchedAt) < Self.cacheLifetime {
            return ProductsSnapshot(products: cached.products, fetchedAt: cached.fetchedAt)
        }
        
        do {
            let products = try await fetchFromNetwork()
            let fetchedAt = now()
            hasFetchedSinceLaunch = true
            await saveCache(products, fetchedAt: fetchedAt)
            return ProductsSnapshot(products: products, fetchedAt: fetchedAt)
        } catch {
            guard let cached else { throw error }
            return ProductsSnapshot(products: cached.products, fetchedAt: cached.fetchedAt, isStale: true)
        }
    }
    
    private func loadCache() async -> CachedProducts? {
        do {
            return try await store.load()
        } catch {
            Self.logger.error("Failed to read the products cache: \(String(describing: error))")
            return nil
        }
    }
    
    private func saveCache(_ products: [ProductResponse], fetchedAt: Date) async {
        do {
            try await store.replace(with: products, fetchedAt: fetchedAt)
        } catch {
            Self.logger.error("Failed to write the products cache: \(String(describing: error))")
        }
    }
    
    private func fetchFromNetwork() async throws(ProductsRepositoryError) -> [ProductResponse] {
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

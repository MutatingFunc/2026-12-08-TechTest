#if DEBUG
import Foundation
import ProductsServiceInterface
import Shared
import SwiftUI

public enum PreviewFixtures {
    private static func image(_ name: String, altText: String? = nil) -> ImageReference {
        ImageReference(url: URL(string: "https://images.invalid/\(name).jpg")!, altText: altText)
    }
    
    public static let product = Product(
        id: 1,
        title: "Speed Leggings",
        description: AttributedString("Your go-to leggings for every run, with sweat-wicking fabric and a secure pocket."),
        type: "Womens Leggings",
        colourName: "Court Blue/White",
        colours: [.blue, .white],
        baseColourNames: ["blue", "white"],
        price: Price(amount: 50, currencyCode: "GBP"),
        isInStock: true,
        labels: [.goingFast, .new],
        featuredImage: image("speed-leggings-front", altText: "Model wearing blue Speed Leggings, front view"),
        images: [
            image("speed-leggings-front", altText: "Model wearing blue Speed Leggings, front view"),
            image("speed-leggings-back", altText: "Back view showing the secure pocket"),
        ],
        sizes: [
            ProductSize(name: "xs", isInStock: true),
            ProductSize(name: "s", isInStock: false),
            ProductSize(name: "m", isInStock: true),
            ProductSize(name: "l", isInStock: true),
        ]
    )
    
    public static let products = [
        product,
        Product(
            id: 2,
            title: "Studio Shorts",
            type: "Womens Shorts",
            colourName: "Navy",
            colours: [.indigo],
            baseColourNames: ["navy"],
            price: Price(amount: 30, currencyCode: "GBP"),
            isInStock: false,
            labels: [.limitedEdition],
            featuredImage: image("studio-shorts")
        ),
        Product(
            id: 3,
            title: "Crew Socks",
            type: "Socks",
            colourName: "Black",
            colours: [.black],
            baseColourNames: ["black"],
            price: Price(amount: 12, currencyCode: "GBP"),
            isInStock: true
        ),
        Product(
            id: 4,
            title: "Lifting Hoodie",
            type: "Mens Hoodies",
            colourName: "Grey Marl",
            colours: [.gray],
            baseColourNames: ["grey"],
            price: Price(amount: 45, currencyCode: "GBP"),
            isInStock: true,
            labels: [.new],
            featuredImage: image("lifting-hoodie")
        ),
    ]
}
#endif

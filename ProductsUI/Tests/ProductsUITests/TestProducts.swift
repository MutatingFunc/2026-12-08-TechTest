import Foundation
import ProductsServiceInterface
import Shared

enum TestProducts {
    static let speedLeggings = Product(
        id: 1,
        title: "Speed Leggings",
        type: "Womens Leggings",
        colourName: "Navy",
        baseColourNames: ["navy"],
        price: Price(amount: 50, currencyCode: "GBP"),
        isInStock: true,
        labels: [.goingFast]
    )
    static let studioShorts = Product(
        id: 2,
        title: "Studio Shorts",
        type: "Womens Shorts",
        colourName: "Court Blue/White",
        baseColourNames: ["blue", "white"],
        price: Price(amount: 30, currencyCode: "GBP"),
        isInStock: false,
        labels: [.new, .limitedEdition]
    )
    static let crewSocks = Product(
        id: 3,
        title: "Crew Socks",
        type: "Socks",
        colourName: "Black",
        baseColourNames: ["black"],
        isInStock: true
    )
    static let all = [speedLeggings, studioShorts, crewSocks]
}

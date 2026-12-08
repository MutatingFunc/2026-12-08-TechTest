import Foundation
import ProductsServiceInterface
import Shared
import SwiftUI

enum SnapshotProducts {
    static let speedLeggings = Product(
        id: 1,
        title: "Speed Leggings",
        description: AttributedString("Sweat-wicking leggings with a secure pocket for every run."),
        type: "Womens Leggings",
        colourName: "Court Blue/White",
        colours: [.blue, .white],
        baseColourNames: ["blue", "white"],
        price: Price(amount: 50, currencyCode: "GBP"),
        isInStock: true,
        labels: [.goingFast, .new],
        sizes: [
            ProductSize(name: "xs", isInStock: true),
            ProductSize(name: "s", isInStock: false),
            ProductSize(name: "m", isInStock: true),
        ]
    )
    static let studioShorts = Product(
        id: 2,
        title: "Studio Shorts",
        type: "Womens Shorts",
        colourName: "Navy",
        colours: [.indigo],
        baseColourNames: ["navy"],
        price: Price(amount: 30, currencyCode: "GBP"),
        isInStock: false,
        labels: [.limitedEdition]
    )
    static let crewSocks = Product(
        id: 3,
        title: "Crew Socks",
        type: "Socks",
        colourName: "Black",
        colours: [.black],
        baseColourNames: ["black"],
        price: Price(amount: 12, currencyCode: "GBP"),
        isInStock: true
    )
    static let all = [speedLeggings, studioShorts, crewSocks]
}

// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "SuggestionsService",
    platforms: [.iOS(.v26)],
    products: [
        .library(
            name: "SuggestionsServiceInterface",
            targets: ["SuggestionsServiceInterface"]
        ),
        .library(
            name: "SuggestionsService",
            targets: ["SuggestionsService"]
        ),
        .library(
            name: "SuggestionsServiceMocks",
            targets: ["SuggestionsServiceMocks"]
        ),
    ],
    dependencies: [
        .package(path: "../ProductsService"),
    ],
    targets: [
        .target(
            name: "SuggestionsServiceInterface",
            dependencies: [
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
            ],
            swiftSettings: swiftSettings,
        ),
        .target(
            name: "SuggestionsService",
            dependencies: [
                "SuggestionsServiceInterface",
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
            ],
            swiftSettings: swiftSettings,
        ),
        .target(
            name: "SuggestionsServiceMocks",
            dependencies: [
                "SuggestionsServiceInterface",
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
            ],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "SuggestionsServiceTests",
            dependencies: [
                "SuggestionsService",
                "SuggestionsServiceInterface",
                "SuggestionsServiceMocks",
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsServiceMocks", package: "ProductsService"),
                .product(name: "ProductsServiceFixtures", package: "ProductsService"),
            ],
            swiftSettings: swiftSettings,
        ),
    ]
)

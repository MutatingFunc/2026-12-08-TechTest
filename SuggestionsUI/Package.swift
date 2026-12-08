// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "SuggestionsUI",
    platforms: [.iOS(.v26)],
    products: [
        .library(
            name: "SuggestionsUI",
            targets: ["SuggestionsUI"]
        ),
    ],
    dependencies: [
        .package(path: "../ProductsService"),
        .package(path: "../ProductsUIComponents"),
        .package(path: "../SuggestionsService"),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.7"),
    ],
    targets: [
        .target(
            name: "SuggestionsUI",
            dependencies: [
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsUIComponents", package: "ProductsUIComponents"),
                .product(name: "SuggestionsServiceInterface", package: "SuggestionsService"),
                .product(name: "SuggestionsServiceMocks", package: "SuggestionsService"),
            ],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "SuggestionsUITests",
            dependencies: [
                "SuggestionsUI",
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsUIComponents", package: "ProductsUIComponents"),
                .product(name: "SuggestionsServiceMocks", package: "SuggestionsService"),
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            swiftSettings: swiftSettings,
        ),
    ]
)

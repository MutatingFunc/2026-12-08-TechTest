// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "HomeUI",
    platforms: [.iOS(.v26)],
    products: [
        .library(
            name: "HomeUI",
            targets: ["HomeUI"]
        ),
    ],
    dependencies: [
        .package(path: "../ProductsService"),
        .package(path: "../ProductsUI"),
        .package(path: "../ProductsUIComponents"),
        .package(path: "../RecentPurchasesService"),
        .package(path: "../RecentPurchasesUI"),
        .package(path: "../Shared"),
        .package(path: "../SuggestionsService"),
        .package(path: "../SuggestionsUI"),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.7"),
    ],
    targets: [
        .target(
            name: "HomeUI",
            dependencies: [
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsUI", package: "ProductsUI"),
                .product(name: "ProductsUIComponents", package: "ProductsUIComponents"),
                .product(name: "RecentPurchasesServiceInterface", package: "RecentPurchasesService"),
                .product(name: "RecentPurchasesServiceMocks", package: "RecentPurchasesService"),
                .product(name: "RecentPurchasesUI", package: "RecentPurchasesUI"),
                .product(name: "SharedUI", package: "Shared"),
                .product(name: "SuggestionsServiceInterface", package: "SuggestionsService"),
                .product(name: "SuggestionsServiceMocks", package: "SuggestionsService"),
                .product(name: "SuggestionsUI", package: "SuggestionsUI"),
            ],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "HomeUITests",
            dependencies: [
                "HomeUI",
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsServiceMocks", package: "ProductsService"),
                .product(name: "ProductsUIComponents", package: "ProductsUIComponents"),
                .product(name: "RecentPurchasesServiceMocks", package: "RecentPurchasesService"),
                .product(name: "SharedUI", package: "Shared"),
                .product(name: "SuggestionsServiceMocks", package: "SuggestionsService"),
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            swiftSettings: swiftSettings,
        ),
    ]
)

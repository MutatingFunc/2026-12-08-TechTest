// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "RecentPurchasesUI",
    platforms: [.iOS(.v26)],
    products: [
        .library(
            name: "RecentPurchasesUI",
            targets: ["RecentPurchasesUI"]
        ),
    ],
    dependencies: [
        .package(path: "../ProductsService"),
        .package(path: "../ProductsUIComponents"),
        .package(path: "../RecentPurchasesService"),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.7"),
    ],
    targets: [
        .target(
            name: "RecentPurchasesUI",
            dependencies: [
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsUIComponents", package: "ProductsUIComponents"),
                .product(name: "RecentPurchasesServiceInterface", package: "RecentPurchasesService"),
                .product(name: "RecentPurchasesServiceMocks", package: "RecentPurchasesService"),
            ],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "RecentPurchasesUITests",
            dependencies: [
                "RecentPurchasesUI",
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsUIComponents", package: "ProductsUIComponents"),
                .product(name: "RecentPurchasesServiceMocks", package: "RecentPurchasesService"),
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            swiftSettings: swiftSettings,
        ),
    ]
)

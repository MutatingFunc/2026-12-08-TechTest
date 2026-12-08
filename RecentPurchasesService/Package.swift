// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "RecentPurchasesService",
    platforms: [.iOS(.v26)],
    products: [
        .library(
            name: "RecentPurchasesServiceInterface",
            targets: ["RecentPurchasesServiceInterface"]
        ),
        .library(
            name: "RecentPurchasesService",
            targets: ["RecentPurchasesService"]
        ),
        .library(
            name: "RecentPurchasesServiceMocks",
            targets: ["RecentPurchasesServiceMocks"]
        ),
    ],
    dependencies: [
        .package(path: "../ProductsService"),
    ],
    targets: [
        .target(
            name: "RecentPurchasesServiceInterface",
            dependencies: [
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
            ],
            swiftSettings: swiftSettings,
        ),
        .target(
            name: "RecentPurchasesService",
            dependencies: [
                "RecentPurchasesServiceInterface",
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
            ],
            swiftSettings: swiftSettings,
        ),
        .target(
            name: "RecentPurchasesServiceMocks",
            dependencies: [
                "RecentPurchasesServiceInterface",
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
            ],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "RecentPurchasesServiceTests",
            dependencies: [
                "RecentPurchasesService",
                "RecentPurchasesServiceInterface",
                "RecentPurchasesServiceMocks",
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsServiceMocks", package: "ProductsService"),
                .product(name: "ProductsServiceFixtures", package: "ProductsService"),
            ],
            swiftSettings: swiftSettings,
        ),
    ]
)

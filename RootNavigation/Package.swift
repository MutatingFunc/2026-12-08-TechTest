// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "RootNavigation",
    platforms: [.iOS(.v26)],
    products: [
        .library(
            name: "RootNavigation",
            targets: ["RootNavigation"]
        ),
    ],
    dependencies: [
        .package(path: "../HomeUI"),
        .package(path: "../ProductsService"),
        .package(path: "../ProductsUI"),
        .package(path: "../RecentPurchasesService"),
        .package(path: "../SettingsUI"),
        .package(path: "../Shared"),
        .package(path: "../SuggestionsService"),
    ],
    targets: [
        .target(
            name: "RootNavigation",
            dependencies: [
                .product(name: "HomeUI", package: "HomeUI"),
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsUI", package: "ProductsUI"),
                .product(name: "RecentPurchasesServiceInterface", package: "RecentPurchasesService"),
                .product(name: "SettingsUI", package: "SettingsUI"),
                .product(name: "SharedUI", package: "Shared"),
                .product(name: "SuggestionsServiceInterface", package: "SuggestionsService"),
            ],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "RootNavigationTests",
            dependencies: [
                "RootNavigation",
                .product(name: "ProductsServiceMocks", package: "ProductsService"),
                .product(name: "RecentPurchasesServiceMocks", package: "RecentPurchasesService"),
                .product(name: "SuggestionsServiceMocks", package: "SuggestionsService"),
            ],
            swiftSettings: swiftSettings,
        ),
    ]
)

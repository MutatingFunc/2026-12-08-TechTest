// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "ProductsUIComponents",
    platforms: [.iOS(.v26)],
    products: [
        .library(
            name: "ProductsUIComponents",
            targets: ["ProductsUIComponents"]
        ),
    ],
    dependencies: [
        .package(path: "../ProductsService"),
        .package(path: "../Shared"),
    ],
    targets: [
        .target(
            name: "ProductsUIComponents",
            dependencies: [
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "Shared", package: "Shared"),
                .product(name: "SharedUI", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "ProductsUIComponentsTests",
            dependencies: [
                "ProductsUIComponents",
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "Shared", package: "Shared"),
                .product(name: "SharedMocks", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
    ]
)

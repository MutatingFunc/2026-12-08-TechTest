// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "ProductsUI",
    platforms: [.iOS(.v26)],
    products: [
        .library(
            name: "ProductsUI",
            targets: ["ProductsUI"]
        ),
    ],
    dependencies: [
        .package(path: "../ProductsService"),
        .package(path: "../ProductsUIComponents"),
        .package(path: "../Shared"),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.7"),
    ],
    targets: [
        .target(
            name: "ProductsUI",
            dependencies: [
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsServiceMocks", package: "ProductsService"),
                .product(name: "ProductsUIComponents", package: "ProductsUIComponents"),
                .product(name: "Shared", package: "Shared"),
                .product(name: "SharedUI", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "ProductsUITests",
            dependencies: [
                "ProductsUI",
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsServiceMocks", package: "ProductsService"),
                .product(name: "ProductsUIComponents", package: "ProductsUIComponents"),
                .product(name: "Shared", package: "Shared"),
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            swiftSettings: swiftSettings,
        ),
    ]
)

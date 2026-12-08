// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "ProductsRepository",
    platforms: [.iOS(.v26)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "ProductsRepositoryInterface",
            targets: ["ProductsRepositoryInterface"]
        ),
        .library(
            name: "ProductsRepository",
            targets: ["ProductsRepository"]
        ),
        .library(
            name: "ProductsRepositoryMocks",
            targets: ["ProductsRepositoryMocks"]
        ),
    ],
    dependencies: [
        .package(path: "../Shared"),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "ProductsRepositoryInterface",
            dependencies: [
                .product(name: "Shared", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
        .target(
            name: "ProductsRepository",
            dependencies: [
                "ProductsRepositoryInterface",
                .product(name: "Shared", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
        .target(
            name: "ProductsRepositoryMocks",
            dependencies: [
                "ProductsRepositoryInterface",
                .product(name: "SharedMocks", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "ProductsRepositoryTests",
            dependencies: [
                "ProductsRepository",
                "ProductsRepositoryInterface",
                "ProductsRepositoryMocks",
                .product(name: "Shared", package: "Shared"),
                .product(name: "SharedMocks", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
    ]
)

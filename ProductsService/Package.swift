// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "ProductsService",
    platforms: [.iOS(.v26)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "ProductsServiceInterface",
            targets: ["ProductsServiceInterface"]
        ),
        .library(
            name: "ProductsService",
            targets: ["ProductsService"]
        ),
        .library(
            name: "ProductsServiceMocks",
            targets: ["ProductsServiceMocks"]
        ),
        .library(
            name: "ProductsServiceFixtures",
            targets: ["ProductsServiceFixtures"]
        ),
    ],
    dependencies: [
        .package(path: "../ProductsRepository"),
        .package(path: "../Shared"),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "ProductsServiceInterface",
            dependencies: [
                .product(name: "Shared", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
        .target(
            name: "ProductsService",
            dependencies: [
                "ProductsServiceInterface",
                .product(name: "ProductsRepositoryInterface", package: "ProductsRepository"),
                .product(name: "Shared", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
        .target(
            name: "ProductsServiceMocks",
            dependencies: [
                "ProductsServiceInterface",
            ],
            swiftSettings: swiftSettings,
        ),
        .target(
            name: "ProductsServiceFixtures",
            dependencies: [
                "ProductsService",
                "ProductsServiceInterface",
                "ProductsServiceMocks",
                .product(name: "ProductsRepository", package: "ProductsRepository"),
                .product(name: "ProductsRepositoryMocks", package: "ProductsRepository"),
                .product(name: "SharedMocks", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "ProductsServiceTests",
            dependencies: [
                "ProductsService",
                "ProductsServiceInterface",
                "ProductsServiceMocks",
                "ProductsServiceFixtures",
                .product(name: "ProductsRepositoryInterface", package: "ProductsRepository"),
                .product(name: "Shared", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
    ]
)

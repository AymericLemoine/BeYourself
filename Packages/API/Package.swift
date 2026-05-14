// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "API",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "API", targets: ["API"]),
    ],
    dependencies: [
        .package(path: "../Models"),
    ],
    targets: [
        .target(
            name: "API",
            dependencies: ["Models"],
            resources: [
                .process("Resources/MockData"),
            ]
        ),
        .testTarget(
            name: "APITests",
            dependencies: ["API", "Models"]
        ),
    ]
)

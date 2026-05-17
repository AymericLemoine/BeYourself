// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Tracking",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "Tracking", targets: ["Tracking"]),
    ],
    targets: [
        .target(name: "Tracking"),
        .testTarget(name: "TrackingTests", dependencies: ["Tracking"]),
    ]
)

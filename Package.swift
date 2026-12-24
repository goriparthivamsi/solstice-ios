// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SolsticeCore",
    platforms: [
        .iOS(.v18),
        .watchOS(.v11),
        .macOS(.v15)
    ],
    products: [
        .library(
            name: "SolsticeCore",
            targets: ["SolsticeCore"]
        )
    ],
    targets: [
        .target(
            name: "SolsticeCore",
            path: "Shared"
        ),
        .testTarget(
            name: "SolsticeCoreTests",
            dependencies: ["SolsticeCore"],
            path: "Tests/SolsticeCoreTests"
        )
    ]
)

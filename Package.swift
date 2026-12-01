// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "rounding",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Rounding", targets: ["Rounding"]),
        .library(name: "Rounding Foundation Integration", targets: ["Rounding Foundation Integration"]),
        .library(name: "Rounding Test Support", targets: ["Rounding Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/order", branch: "main")
    ],
    targets: [
        .target(name: "Rounding", dependencies: [.product(name: "Order", package: "order")], path: "Sources/Rounding"),
        .target(name: "Rounding Foundation Integration", dependencies: [.target(name: "Rounding")], path: "Sources/Rounding Foundation Integration"),
        .target(name: "Rounding Test Support", dependencies: [.target(name: "Rounding")], path: "Tests/Support"),
        .testTarget(name: "Rounding Tests", dependencies: [.target(name: "Rounding"), .target(name: "Rounding Test Support")], path: "Tests/Rounding Tests"),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}

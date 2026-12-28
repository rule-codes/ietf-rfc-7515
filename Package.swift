// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-7515",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 7515", targets: ["IETF RFC 7515"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Parser", "Serializer"]),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 7515",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "ASCII Grammar", package: "ascii"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 7515 Tests",
            dependencies: [
                .target(name: "IETF RFC 7515")
            ],
            exclude: ["Fixtures"]
        ),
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

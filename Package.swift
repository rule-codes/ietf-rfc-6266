// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-6266",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 6266", targets: ["IETF RFC 6266"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2183", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5646", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8187", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main", traits: ["Coder"]),
        .package(url: "https://github.com/rule-codes/serializer", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 6266",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 2183", package: "ietf-rfc-2183"),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646"),
                .product(name: "IETF RFC 8187", package: "ietf-rfc-8187"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "Serializer", package: "serializer"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 6266 Tests",
            dependencies: [
                .target(name: "IETF RFC 6266"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 2183", package: "ietf-rfc-2183"),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646"),
                .product(name: "IETF RFC 8187", package: "ietf-rfc-8187"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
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

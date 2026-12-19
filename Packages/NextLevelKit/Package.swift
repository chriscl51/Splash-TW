// swift-tools-version: 6.0
// Swift 6 language mode (strict concurrency) is the default for tools-version 6.0.
import PackageDescription

/// Every feature module depends only on these shared modules.
let featureDeps: [Target.Dependency] = ["CoreModels", "AppStrings", "DesignSystem", "AppEnvironment"]

let package = Package(
    name: "NextLevelKit",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        // The app target only links AppFeature; it pulls in everything else.
        .library(name: "AppFeature", targets: ["AppFeature"])
    ],
    targets: [
        // MARK: Foundation layer (no SwiftUI)
        .target(name: "CoreModels"),
        .target(name: "AppStrings", dependencies: ["CoreModels"]),
        .target(name: "DataServices", dependencies: ["CoreModels", "AppStrings"]),

        // MARK: Shared UI layer
        .target(name: "DesignSystem", dependencies: ["CoreModels"]),
        .target(name: "AppEnvironment", dependencies: ["CoreModels", "DataServices"]),

        // MARK: Features (never import each other)
        .target(name: "FeatureDiscover", dependencies: featureDeps),
        .target(name: "FeatureVibeMatch", dependencies: featureDeps),
        .target(name: "FeatureExperience", dependencies: featureDeps),
        .target(name: "FeatureBooking", dependencies: featureDeps),
        .target(name: "FeatureTrips", dependencies: featureDeps),
        .target(name: "FeatureProfile", dependencies: featureDeps),

        // MARK: Composition root (wires features together)
        .target(
            name: "AppFeature",
            dependencies: featureDeps + [
                "FeatureDiscover", "FeatureVibeMatch", "FeatureExperience",
                "FeatureBooking", "FeatureTrips", "FeatureProfile"
            ]
        ),

        // MARK: Tests
        .testTarget(name: "CoreModelsTests", dependencies: ["CoreModels"]),
        .testTarget(name: "AppStringsTests", dependencies: ["AppStrings", "CoreModels"]),
        .testTarget(name: "DataServicesTests", dependencies: ["DataServices", "CoreModels"]),
        .testTarget(name: "AppEnvironmentTests", dependencies: ["AppEnvironment", "DataServices", "CoreModels"])
    ]
)

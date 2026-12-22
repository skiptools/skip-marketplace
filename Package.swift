// swift-tools-version: 5.9
// This is a Skip (https://skip.dev) package.
import PackageDescription

let package = Package(
    name: "skip-marketplace",
    defaultLocalization: "en",
    platforms: [.iOS(.v16), .macCatalyst(.v16), .macOS(.v13)],
    products: [
        .library(name: "SkipMarketplace", type: .dynamic, targets: ["SkipMarketplace"]),
    ],
    dependencies: [
        .package(url: "https://github.com/skiptools/skip.git", from: "1.6.27"),
        .package(url: "https://github.com/skiptools/skip-ui.git", from: "1.0.0")
    ],
    targets: [
        .target(name: "SkipMarketplace", dependencies: [
            .product(name: "SkipUI", package: "skip-ui")
        ], resources: [.process("Resources")], plugins: [.plugin(name: "skipstone", package: "skip")]),
        .testTarget(name: "SkipMarketplaceTests", dependencies: [
            "SkipMarketplace",
            .product(name: "SkipTest", package: "skip")
        ], resources: [.process("Resources")], plugins: [.plugin(name: "skipstone", package: "skip")]),
    ]
)

if Context.environment["SKIP_BRIDGE"] ?? "0" != "0" {
    package.dependencies += [.package(url: "https://github.com/skiptools/skip-fuse-ui.git", from: "1.0.0")]
    package.targets.forEach({ target in
        target.dependencies += [.product(name: "SkipFuseUI", package: "skip-fuse-ui")]
    })
    // all library types must be dynamic to support bridging
    package.products = package.products.map({ product in
        guard let libraryProduct = product as? Product.Library else { return product }
        return .library(name: libraryProduct.name, type: .dynamic, targets: libraryProduct.targets)
    })
}

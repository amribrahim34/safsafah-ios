// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "SafsafahCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "SafsafahCore", targets: ["SafsafahCore"])],
    targets: [
        .target(name: "SafsafahCore"),
        .testTarget(name: "SafsafahCoreTests", dependencies: ["SafsafahCore"]),
    ]
)

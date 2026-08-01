// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "QPay",
    platforms: [.iOS(.v16)],
    targets: [
        .target(name: "QPay", path: "QPay"),
    ]
)

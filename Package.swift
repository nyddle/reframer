// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Reframer",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "Reframer",
            path: "Sources"
        )
    ]
)

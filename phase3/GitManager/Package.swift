// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "GitManager",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "GitManager",
            path: "GitManager"
        )
    ]
)

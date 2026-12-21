// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Federfuchs",
    platforms: [.macOS(.v26)],
    targets: [
        // Rules and data logic with no SwiftUI, so tests run without the app.
        .target(name: "FederfuchsKit"),
        .executableTarget(
            name: "Federfuchs",
            dependencies: ["FederfuchsKit"],
            // App code runs on the main thread unless you say otherwise.
            swiftSettings: [.defaultIsolation(MainActor.self)]
        ),
        .testTarget(name: "FederfuchsKitTests", dependencies: ["FederfuchsKit"]),
        .testTarget(name: "FederfuchsTests", dependencies: ["Federfuchs", "FederfuchsKit"],
                    swiftSettings: [.defaultIsolation(MainActor.self)]),
    ]
)

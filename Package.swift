// swift-tools-version: 6.2.3
import PackageDescription

// The standard-IO server runs on the host. Keep MCP's OS floor out of iOS capture.
let mcp = Target.Dependency.product(
    name: "MCP", package: "swift-sdk", condition: .when(platforms: [.macOS, .linux])
)

let package = Package(
    name: "Screener",
    platforms: [.iOS(.v16), .macOS(.v15)],
    products: [
        .library(name: "ScreenerCore", targets: ["ScreenerCore"]),
        .library(name: "ScreenerKit", targets: ["ScreenerKit"]),
        .library(name: "ScreenerScreenCaptureKit", targets: ["ScreenerScreenCaptureKit"]),
        .library(name: "ScreenerMCP", targets: ["ScreenerMCP"]),
        .executable(name: "screener-mcp", targets: ["screener-mcp"]),
        .executable(name: "screener-benchmarks", targets: ["screener-benchmarks"]),
    ],
    dependencies: [
        .package(url: "https://github.com/modelcontextprotocol/swift-sdk.git", from: "1.0.0"),
        .package(url: "https://github.com/swiftlang/swift-docc-plugin", from: "1.5.0"),
    ],
    targets: [
        .target(name: "ScreenerCore"),
        .target(name: "ScreenerKit", dependencies: ["ScreenerCore"]),
        .target(name: "ScreenerScreenCaptureKit", dependencies: ["ScreenerKit"]),
        .target(name: "ScreenerMCP", dependencies: ["ScreenerCore", "ScreenerKit", "ScreenerScreenCaptureKit", mcp]),
        .executableTarget(name: "screener-mcp", dependencies: ["ScreenerMCP", mcp]),
        .executableTarget(name: "screener-benchmarks", dependencies: ["ScreenerCore", "ScreenerMCP"]),
        .testTarget(name: "ScreenerBenchmarksTests", dependencies: ["screener-benchmarks"]),
        .testTarget(name: "ScreenerCoreTests", dependencies: ["ScreenerCore"]),
        .testTarget(name: "ScreenerKitTests", dependencies: ["ScreenerKit", "ScreenerCore"]),
        .testTarget(name: "ScreenerMCPTests", dependencies: ["ScreenerMCP", "ScreenerCore", "ScreenerKit", mcp]),
    ]
)

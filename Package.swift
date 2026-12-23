// swift-tools-version:5.9
import PackageDescription

// Núcleo puro (Foundation) do RotaCerta iOS: mesma lógica do Android,
// testável em qualquer plataforma com Swift. A camada SwiftUI/ReplayKit
// vive em App/ e só compila com Xcode/macOS.
let package = Package(
    name: "RotaCertaCore",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [.library(name: "RotaCertaCore", targets: ["RotaCertaCore"])],
    targets: [
        .target(name: "RotaCertaCore"),
        .testTarget(name: "RotaCertaCoreTests", dependencies: ["RotaCertaCore"]),
    ]
)

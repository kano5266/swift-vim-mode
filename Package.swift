// swift-tools-version:6.2
import PackageDescription

let package = Package(
  name: "VimMode",
  platforms: [.macOS("26.0")],
  products: [.library(name: "VimMode", targets: ["VimMode"])],
  targets: [
    .target(name: "VimMode", exclude: ["DEVIATIONS.md"], swiftSettings: [.defaultIsolation(MainActor.self)]),
    .executableTarget(name: "VimModeDemo", dependencies: ["VimMode"], path: "Examples/VimModeDemo"),
    .testTarget(
      name: "VimModeTests", dependencies: ["VimMode"],
      resources: [.copy("vim_test.js"), .copy("suite.js"), .copy("swift-suite.js")],
      swiftSettings: [.defaultIsolation(MainActor.self)]),
  ]
)

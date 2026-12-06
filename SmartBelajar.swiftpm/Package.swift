// swift-tools-version: 5.9
import PackageDescription
import AppleProductTypes
let package = Package(name: "SmartBelajar", platforms: [.iOS("16.0")], products: [.iOSApplication(name: "Smart Belajar SK", targets: ["AppModule"], bundleIdentifier: "com.family.smartbelajar", teamIdentifier: "", displayVersion: "1.0", bundleVersion: "1", appIcon: .placeholder(icon: .star), accentColor: .presetColor(.blue), supportedDeviceFamilies: [.pad], supportedInterfaceOrientations: [.portrait, .landscapeLeft, .landscapeRight])], targets: [.executableTarget(name: "AppModule", path: "Sources")])

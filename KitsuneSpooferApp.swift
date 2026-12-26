import SwiftUI

@main
struct KitsuneSpooferApp: App {
    @StateObject private var simulator = LocationSimulator()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(simulator)
                .preferredColorScheme(.dark)
        }
    }
}

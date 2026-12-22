import SwiftUI

@main
struct LGRemoteApp: App {
    @StateObject private var client = LGWebOSClient()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(client)
                .preferredColorScheme(.dark)
        }
    }
}

import SwiftUI

@main
struct CikeApp: App {
    @StateObject private var store = MomentStore()
    // test
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}

import SwiftUI

@main
struct TestAppApp: App {
    var body: some Scene {
        WindowGroup {
            TabView() {
                
                Tab("Callback", systemImage: "arrow.uturn.backward.circle") {
                    CallbackMigrationView()
                }
                
                Tab("Combine", systemImage: "dot.radiowaves.left.and.right") {
                    CombineMigrationView()
                }
                
                Tab("Async", systemImage: "clock.arrow.circlepath") {
                    AsyncView()
                }
            }
        }
    }
}

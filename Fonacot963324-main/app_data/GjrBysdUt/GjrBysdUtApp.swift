import SwiftUI

@main
struct GjrBysdUtApp: App {
    init() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "useDemoData") == nil {
            #if targetEnvironment(simulator)
            defaults.set(true, forKey: "useDemoData")
            #else
            defaults.set(false, forKey: "useDemoData")
            #endif
        }

    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

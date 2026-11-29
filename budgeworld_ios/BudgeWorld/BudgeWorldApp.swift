import SwiftUI

@main
struct BudgeWorldApp: App {
    var body: some Scene {
        WindowGroup {
            WorldHubView()
                .preferredColorScheme(.light)
        }
    }
}

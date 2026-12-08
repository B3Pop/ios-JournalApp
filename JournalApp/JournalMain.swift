import SwiftUI
import SwiftData

@main struct JournalMain: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                // Applies the user's Light/Dark/System choice app-wide.
                .appAppearance()
        }
        // Creates a persistent on-disk store so entries survive app relaunches.
        .modelContainer(for: JournalEntry.self)
    }
}

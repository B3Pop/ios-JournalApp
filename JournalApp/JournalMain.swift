import SwiftUI
import SwiftData

@main struct JournalMain: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // Creates a persistent on-disk store so entries survive app relaunches.
        .modelContainer(for: JournalEntry.self)
    }
}

import SwiftUI

/// The user's preferred app appearance, persisted with `@AppStorage`.
enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    static let storageKey = "appAppearance"

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var systemImage: String {
        switch self {
        case .system: "circle.lefthalf.filled"
        case .light: "sun.max"
        case .dark: "moon"
        }
    }

    /// `nil` lets the app follow the system setting.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    #if canImport(UIKit)
    var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .system: .unspecified
        case .light: .light
        case .dark: .dark
        }
    }
    #endif
}

/// Applies the user's saved appearance choice to the app's windows.
///
/// This sets the window's interface style directly rather than using
/// `preferredColorScheme`, because switching `preferredColorScheme` back to
/// `nil` doesn't reliably return the window to the system appearance.
private struct AppAppearanceModifier: ViewModifier {
    @AppStorage(AppAppearance.storageKey) private var appearance: AppAppearance = .system

    func body(content: Content) -> some View {
        #if canImport(UIKit)
        content
            .onChange(of: appearance, initial: true) { _, newValue in
                let windows = UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .flatMap(\.windows)
                for window in windows {
                    window.overrideUserInterfaceStyle = newValue.interfaceStyle
                }
            }
        #else
        content
            .preferredColorScheme(appearance.colorScheme)
        #endif
    }
}

extension View {
    /// Keeps the app's light/dark appearance in sync with the user's saved choice.
    func appAppearance() -> some View {
        modifier(AppAppearanceModifier())
    }
}

extension Color {
    /// The app's green brand color, defined in the asset catalog with light and dark variants.
    static let brand = Color("AccentColor")
}

extension Mood {
    /// A system color associated with each mood. System colors adapt to light and dark mode.
    var tint: Color {
        switch self {
        case .great: .green
        case .good: .mint
        case .okay: .yellow
        case .bad: .orange
        case .awful: .indigo
        }
    }
}

/// A compact capsule showing a mood's emoji and name.
struct MoodBadge: View {
    let mood: Mood

    var body: some View {
        HStack(spacing: 4) {
            Text(mood.emoji)
            Text(mood.displayName)
                .fontWeight(.medium)
        }
        .font(.subheadline)
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(mood.tint.opacity(0.18), in: .capsule)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Mood: \(mood.displayName)")
    }
}

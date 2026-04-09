import Foundation

// 🎓 LEARNING: SceneContext defines the "role" or "type" of a scene
// This is YOUR custom enum - iOS doesn't have this concept built-in
// It helps your app understand what each scene is supposed to do
//
// 💡 PATTERN: Use contexts to differentiate scene behavior and UI

enum SceneContext: Int, Codable {
    // 🎓 LEARNING: RawValue = Int allows easy UserDefaults storage
    
    case primary      // Main app window (default)
    case secondary    // Secondary/detail window
    case compact      // Minimal/quick access window
    case settings     // Settings/configuration window
    
    // 💡 PATTERN: Human-readable names for debugging
    var name: String {
        switch self {
        case .primary:
            return "Primary"
        case .secondary:
            return "Secondary"
        case .compact:
            return "Compact"
        case .settings:
            return "Settings"
        }
    }
    
    // 💡 PATTERN: Description of what this scene type should show
    var description: String {
        switch self {
        case .primary:
            return "Full-featured main app window with complete functionality"
        case .secondary:
            return "Secondary window for multitasking or detail views"
        case .compact:
            return "Minimal window with quick access to key features"
        case .settings:
            return "Dedicated settings and configuration window"
        }
    }
    
    // 💡 PATTERN: Default context when none is specified
    static let defaultContext: SceneContext = .primary
}

import UIKit

// 🎓 LEARNING: SceneManager is a centralized coordinator for ALL scenes
// This is a DESIGN PATTERN - not built into iOS, but essential for multi-scene apps
// 
// Why needed?
// - Scenes need to know about each other sometimes
// - Need to track which scenes are active
// - Need to coordinate cross-scene operations
//
// 💡 PATTERN: Singleton provides global access from any scene
// ⚠️ IMPORTANT: Use weak references to avoid retain cycles!

final class SceneManager {
    
    // 💡 PATTERN: Singleton instance
    static let shared = SceneManager()
    
    // Keys for passing context via UISceneSession.userInfo
    enum UserInfoKeys {
        static let sceneContext = "sceneContext"
        static let activationReason = "activationReason"
    }
    
    // 🎓 LEARNING: Track active SceneDelegates (weak to avoid retain cycles)
    private var activeScenes: [String: WeakSceneDelegate] = [:]
    
    // Thread safety
    private let lock = NSLock()
    
    private init() {
        print("🎬 [SceneManager] Initialized")
    }
    
    // MARK: - Scene Registration
    
    // 💡 PATTERN: Called by SceneDelegate when a scene connects
    func register(sceneDelegate: SceneDelegate, session: UISceneSession) {
        lock.lock()
        defer { lock.unlock() }
        
        let identifier = session.persistentIdentifier
        activeScenes[identifier] = WeakSceneDelegate(sceneDelegate)
        
        print("🎬 [SceneManager] Registered scene: \(identifier)")
        print("🎬 [SceneManager] Total active scenes: \(activeScenes.count)")
        
        // 🎓 LEARNING: Store scene context in session for later retrieval
        // This persists across app launches!
        if session.userInfo == nil {
            // Note: userInfo is immutable after scene creation
            // So we store context elsewhere if needed dynamically
        }
    }
    
    // 💡 PATTERN: Called by SceneDelegate when a scene disconnects
    func unregister(sceneDelegate: SceneDelegate) {
        lock.lock()
        defer { lock.unlock() }
        
        // Find and remove this scene
        let identifierToRemove = activeScenes.first { _, weakRef in
            weakRef.value === sceneDelegate
        }?.key
        
        if let identifier = identifierToRemove {
            activeScenes.removeValue(forKey: identifier)
            print("🎬 [SceneManager] Unregistered scene: \(identifier)")
        }
        
        print("🎬 [SceneManager] Total active scenes: \(activeScenes.count)")
    }
    
    // MARK: - Scene Queries
    
    // 💡 PATTERN: Get count of active scenes
    var activeSceneCount: Int {
        lock.lock()
        defer { lock.unlock() }
        // Clean up nil entries
        activeScenes = activeScenes.filter { $0.value.value != nil }
        return activeScenes.count
    }
    
    // 💡 PATTERN: Get all active scene contexts
    func getActiveSceneInfo() -> [SceneInfo] {
        lock.lock()
        defer { lock.unlock() }
        
        return activeScenes.compactMap { _, weakRef -> SceneInfo? in
            guard let sceneDelegate = weakRef.value else { return nil }
            return SceneInfo(
                identifier: sceneDelegate.sceneIdentifier,
                context: sceneDelegate.sceneContext,
                isActive: true
            )
        }
    }
    
    // MARK: - Scene Lifecycle Notifications
    
    func sceneDidBecomeActive(_ sceneDelegate: SceneDelegate) {
        print("🎬 [SceneManager] Scene became active: \(sceneDelegate.sceneIdentifier)")
        // 💡 PATTERN: Notify other scenes if needed
        NotificationCenter.default.post(
            name: .sceneDidBecomeActive,
            object: nil,
            userInfo: [UserInfoKeys.sceneContext: sceneDelegate.sceneContext.rawValue]
        )
    }
    
    func sceneWillResignActive(_ sceneDelegate: SceneDelegate) {
        print("🎬 [SceneManager] Scene will resign: \(sceneDelegate.sceneIdentifier)")
    }
    
    // MARK: - Scene Activation
    
    // 💡 PATTERN: Programmatically request a new scene with specific context
    func requestNewScene(with context: SceneContext) {
        guard let windowScene = UIApplication.shared.connectedScenes.first(where: { $0 is UIWindowScene }) as? UIWindowScene else {
            print("🎬 [SceneManager] No window scene available to request activation from")
            return
        }
        
        // 🎓 LEARNING: Create user activity to pass context to the new scene
        let userActivity = NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)
        userActivity.userInfo = [UserInfoKeys.sceneContext: context.rawValue]
        
        // 💡 PATTERN: Request scene activation
        let options = UIWindowScene.ActivationRequestOptions()
        // On iPad, you can specify preferred position
        // options.preferredScenePosition = .secondary
        
        UIApplication.shared.requestSceneSessionActivation(
            nil, // nil = create new scene
            userActivity: userActivity,
            options: options,
            errorHandler: { error in
                print("🎬 [SceneManager] Failed to activate scene: \(error.localizedDescription)")
            }
        )
        
        print("🎬 [SceneManager] Requested new scene with context: \(context.name)")
    }
}

// MARK: - Helper Types

// 🎓 LEARNING: Weak wrapper to avoid retain cycles
// SceneDelegate holds strong ref to SceneManager (via shared instance)
// SceneManager must hold weak ref back to SceneDelegate
private class WeakSceneDelegate {
    weak var value: SceneDelegate?
    
    init(_ sceneDelegate: SceneDelegate) {
        self.value = sceneDelegate
    }
}

// 🎓 LEARNING: Simple struct to represent scene info for debugging
struct SceneInfo {
    let identifier: String
    let context: SceneContext
    let isActive: Bool
}

// MARK: - Notification Names

extension Notification.Name {
    static let sceneDidBecomeActive = Notification.Name("sceneDidBecomeActive")
    static let sceneWillResignActive = Notification.Name("sceneWillResignActive")
    static let sceneContextChanged = Notification.Name("sceneContextChanged")
}

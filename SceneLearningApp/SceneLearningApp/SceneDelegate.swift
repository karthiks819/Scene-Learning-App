import UIKit

// 🎓 LEARNING: SceneDelegate manages the lifecycle of ONE specific scene
// Each scene gets its OWN SceneDelegate instance
// On iPad with multiple windows, there are MULTIPLE SceneDelegate objects running simultaneously
//
// 🔍 INTERNAL: Think of SceneDelegate as "the controller for this window"
// While AppDelegate manages the app, SceneDelegate manages THIS scene's UI

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    
    // 🎓 LEARNING: Unique identifier for THIS scene instance
    // Used for debugging and understanding which scene is which
    var sceneIdentifier: String = "unknown"
    
    // 💡 PATTERN: Track the scene's role/context
    var sceneContext: SceneContext = .primary

    // 🔍 INTERNAL: Called when this scene is being created and connected
    // This is where you setup the window and root view controller for THIS scene
    //
    // ⚠️ IMPORTANT: Each scene gets its own window! Don't share windows across scenes
    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        
        // 🎓 LEARNING: Generate a readable identifier for logging
        sceneIdentifier = String(session.persistentIdentifier.prefix(8))
        print("🪟 [SceneDelegate:\(sceneIdentifier)] Scene will connect")
        
        // 💡 PATTERN: Determine scene context from session info
        if let contextRaw = session.userInfo?[SceneManager.UserInfoKeys.sceneContext] as? Int,
           let context = SceneContext(rawValue: contextRaw) {
            sceneContext = context
            print("🪟 [SceneDelegate:\(sceneIdentifier)] Context: \(context.name)")
        }
        
        // ⚠️ IMPORTANT: Must cast to UIWindowScene - other scene types exist (CarPlay, etc.)
        guard let windowScene = (scene as? UIWindowScene) else {
            print("🪟 [SceneDelegate:\(sceneIdentifier)] ERROR: Not a window scene")
            return
        }
        
        // 🎓 LEARNING: Create a NEW UIWindow for THIS scene
        // Each scene has its own window hierarchy
        self.window = UIWindow(windowScene: windowScene)
        guard let window = self.window else { return }
        
        // 💡 PATTERN: Choose root view controller based on scene context
        let rootViewController = createRootViewController(for: sceneContext)
        print("🪟 [SceneDelegate:\(sceneIdentifier)] Created root VC: \(type(of: rootViewController))")
        
        // Embed in navigation controller for navigation stack
        let navigationController = UINavigationController(rootViewController: rootViewController)
        navigationController.navigationBar.prefersLargeTitles = true
        
        // 🎓 LEARNING: Set window root and make it key and visible
        // "Key window" = the window receiving user events
        // "Visible" = the window is shown on screen
        window.rootViewController = navigationController
        window.makeKeyAndVisible()
        
        // 💡 PATTERN: Register this scene with the SceneManager for coordination
        SceneManager.shared.register(sceneDelegate: self, session: session)
        
        // 🎓 LEARNING: Log window setup complete
        print("🪟 [SceneDelegate:\(sceneIdentifier)] Window setup complete - Context: \(sceneContext.name)")
    }

    // MARK: - Scene Lifecycle Methods
    
    // 🔍 INTERNAL: Called when scene moves from background to foreground
    // The scene's UI is now visible and interactive
    func sceneDidBecomeActive(_ scene: UIScene) {
        print("🪟 [SceneDelegate:\(sceneIdentifier)] Scene became ACTIVE")
        
        // 💡 PATTERN: Refresh data when scene becomes active
        // For example, refresh network data, update UI
        SceneManager.shared.sceneDidBecomeActive(self)
    }
    
    // 🔍 INTERNAL: Called when scene is about to move to background
    // UI is still visible but about to be obscured
    func sceneWillResignActive(_ scene: UIScene) {
        print("🪟 [SceneDelegate:\(sceneIdentifier)] Scene will resign active")
        
        // 💡 PATTERN: Save state, pause ongoing tasks
        // Don't do heavy processing here - you have limited time
        SceneManager.shared.sceneWillResignActive(self)
    }
    
    // 🔍 INTERNAL: Called when scene transitions from background to foreground
    // Use this to refresh UI before scene becomes active
    func sceneWillEnterForeground(_ scene: UIScene) {
        print("🪟 [SceneDelegate:\(sceneIdentifier)] Scene will enter foreground")
        
        // 💡 PATTERN: Update UI that might be stale after being in background
        // For example, refresh timestamps, check for new data
    }
    
    // 🔍 INTERNAL: Called when scene transitions from foreground to background
    // Scene is still alive but not visible
    func sceneDidEnterBackground(_ scene: UIScene) {
        print("🪟 [SceneDelegate:\(sceneIdentifier)] Scene did enter background")
        
        // 💡 PATTERN: Save critical data here
        // This is called BEFORE scene termination
    }
    
    // 🔍 INTERNAL: Called when scene is being destroyed
    // This is your LAST chance to cleanup
    func sceneDidDisconnect(_ scene: UIScene) {
        print("🪟 [SceneDelegate:\(sceneIdentifier)] Scene disconnected")
        
        // 💡 PATTERN: Unregister from SceneManager
        SceneManager.shared.unregister(sceneDelegate: self)
        
        // 🎓 LEARNING: Release any resources specific to this scene
        // The window will be deallocated after this
    }
    
    // MARK: - Helper Methods
    
    // 💡 PATTERN: Factory method to create appropriate root VC based on context
    private func createRootViewController(for context: SceneContext) -> UIViewController {
        switch context {
        case .primary:
            // Full-featured home screen
            return HomeViewController()
        case .secondary:
            // Compact/quick view
            let vc = HomeViewController()
            vc.title = "Quick View"
            return vc
        case .compact:
            // Minimal view
            return HomeViewController()
        case .settings:
            // Settings-only view
            return SettingsViewController()
        }
    }
}

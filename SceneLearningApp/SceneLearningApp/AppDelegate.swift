import UIKit

// 🎓 LEARNING: AppDelegate is the APP-WIDE lifecycle manager
// It handles tasks that apply to the ENTIRE app, not individual scenes
// There is ONLY ONE AppDelegate instance, regardless of how many scenes exist

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    // 🔍 INTERNAL: This is called ONCE when the app launches
    // BEFORE any scenes are created
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        print("🏛 [AppDelegate] App launched")
        
        // 🎓 LEARNING: This is where you'd setup app-wide services
        // - Analytics initialization
        // - Network manager setup
        // - Core Data stack (if not scene-specific)
        // - Push notifications registration
        
        return true
    }

    // 🔍 INTERNAL: Called when iOS wants to create a NEW scene
    // This happens when:
    //   1. App launches for the first time
    //   2. User creates a new window (iPad multitasking)
    //   3. App programmatically requests a new scene
    //
    // 💡 PATTERN: Return a UISceneConfiguration that tells iOS:
    //   - What SceneDelegate class to use
    //   - What configuration name to associate with this scene
    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        
        // 🎓 LEARNING: connectingSceneSession contains info about WHY the scene is being created
        // options.userActivities can tell you if this is a restoration or fresh creation
        
        print("🏛 [AppDelegate] Creating scene for session: \(connectingSceneSession.persistentIdentifier.prefix(8))")
        
        // 💡 PATTERN: You can customize configuration based on scene role
        // For example, different scenes for different purposes
        let configuration = UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )
        
        // 🎓 LEARNING: This tells iOS which SceneDelegate class to instantiate
        // You could return different classes based on the role or options
        configuration.delegateClass = SceneDelegate.self
        
        // 💡 PATTERN: You could pass initial context via connectingSceneSession.userInfo
        // This is how you "configure" a scene before it's even created
        
        return configuration
    }

    // 🔍 INTERNAL: Called when scenes are destroyed (user closes them on iPad)
    // iOS calls this AFTER SceneDelegate.sceneDidDisconnect
    //
    // 💡 PATTERN: Use this to cleanup any app-level tracking of destroyed scenes
    func application(_ application: UIApplication,
                     didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        
        print("🏛 [AppDelegate] Discarded sessions: \(sceneSessions.count)")
        
        // 🎓 LEARNING: This is where you'd cleanup references to closed scenes
        // For example, if you tracked scenes in a manager, remove them here
        sceneSessions.forEach { session in
            print("  - Session discarded: \(session.persistentIdentifier)")
        }
    }

    // MARK: - App Lifecycle Methods (Scene-independent)

    // 🎓 LEARNING: These are called ONCE for the entire app
    // NOT per-scene! Scenes have their own lifecycle in SceneDelegate
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        print("🏛 [AppDelegate] App became active")
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        print("🏛 [AppDelegate] App will resign active")
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        print("🏛 [AppDelegate] App entered background")
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        print("🏛 [AppDelegate] App will enter foreground")
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        print("🏛 [AppDelegate] App will terminate")
    }
}

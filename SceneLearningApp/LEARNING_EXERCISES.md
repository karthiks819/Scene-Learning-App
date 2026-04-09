# UIScene Learning Exercises

## 🎯 How to Use This Guide

This guide provides hands-on exercises to deepen your understanding of UIScene architecture. 
Complete each exercise in order, as they build on previous concepts.

---

## Exercise 1: Understand Single Scene (iPhone)

**Goal:** Observe how a single scene works on iPhone

### Steps:
1. Open the project in Xcode
2. Select **iPhone simulator**
3. Run the app (Cmd+R)
4. Watch the Xcode console for logs

### What to Observe:
```
Expected console output:
🏛 [AppDelegate] App launched
🏛 [AppDelegate] Creating scene for session: <UUID>
🪟 [SceneDelegate:<UUID>] Scene will connect
🪟 [SceneDelegate:<UUID>] Context: Primary
🪟 [SceneDelegate:<UUID>] Created root VC: HomeViewController
🪟 [SceneDelegate:<UUID>] Window setup complete - Context: Primary
🎬 [SceneManager] Registered scene: <UUID>
🪟 [SceneDelegate:<UUID>] Scene became ACTIVE
📱 [HomeVC:<UUID>] viewDidLoad
```

### Questions to Answer:
1. How many times is `AppDelegate.didFinishLaunching` called?
2. How many times is `SceneDelegate.willConnectTo` called?
3. What is the scene identifier?
4. What is the scene context?

### ✅ Expected Answers:
1. Once (app launch)
2. Once (first scene creation)
3. First 8 characters of UUID
4. Primary

---

## Exercise 2: Trace Scene Lifecycle

**Goal:** Understand the scene lifecycle methods and when they're called

### Steps:
1. Run the app on iPhone simulator
2. Note the console output when app launches
3. Press **Home button** (Cmd+Shift+H) to background the app
4. Tap the app icon to bring it to foreground again
5. Observe console logs

### What to Observe:
```
When backgrounding:
🪟 [SceneDelegate] Scene will resign active
🎬 [SceneManager] Scene will resign: <UUID>
🪟 [SceneDelegate] Scene did enter background

When foregrounding:
🪟 [SceneDelegate] Scene will enter foreground
🪟 [SceneDelegate] Scene became ACTIVE
🎬 [SceneManager] Scene became active: <UUID>
```

### Questions to Answer:
1. Which lifecycle methods are called when backgrounding?
2. Which methods are called when foregrounding?
3. Why isn't `willConnectTo` called when reopening?
4. What's the difference between `willResignActive` and `didEnterBackground`?

### ✅ Expected Answers:
1. `willResignActive`, `didEnterBackground`
2. `willEnterForeground`, `didBecomeActive`
3. Scene already exists, just moving to foreground
4. `willResignActive` = about to lose focus, `didEnterBackground` = now in background

---

## Exercise 3: Explore Scene Context

**Goal:** Understand how scene contexts work and how they're used

### Steps:
1. Open `SceneContext.swift`
2. Read the enum and its properties
3. Open `SceneDelegate.swift`
4. Find where `sceneContext` is determined
5. Find where it's used to create root view controllers

### Code to Study:
```swift
// In SceneDelegate.swift
if let contextRaw = session.userInfo?[SceneManager.UserInfoKeys.sceneContext] as? Int,
   let context = SceneContext(rawValue: contextRaw) {
    sceneContext = context
}

// Later used to create appropriate VC:
private func createRootViewController(for context: SceneContext) {
    switch context {
    case .primary:
        return HomeViewController()
    case .settings:
        return SettingsViewController()
    // etc...
    }
}
```

### Exercise:
1. Add a new scene context case: `.help`
2. Create a `HelpViewController.swift` (simple VC with a label)
3. Update `createRootViewController` to handle `.help` case
4. Add a button in HomeVC to open help scene

---

## Exercise 4: Understand SceneManager

**Goal:** Learn how scenes are tracked and coordinated

### Steps:
1. Open `SceneManager.swift`
2. Study the `register` and `unregister` methods
3. Add a breakpoint in `register(sceneDelegate:session:)`
4. Run the app and inspect the breakpoint

### What to Observe:
```
At breakpoint, examine:
• activeScenes dictionary
• WeakSceneDelegate wrapper
• Scene identifier
• Session userInfo
```

### Exercise:
1. Add a method to SceneManager: `func getSceneCount(by context: SceneContext) -> Int`
2. This should return how many scenes of a specific context are active
3. Test by calling this method from HomeVC

### Solution:
```swift
func getSceneCount(by context: SceneContext) -> Int {
    lock.lock()
    defer { lock.unlock() }
    return activeScenes.filter { _, weakRef in
        weakRef.value?.sceneContext == context
    }.count
}
```

---

## Exercise 5: Cross-Scene Data Sharing

**Goal:** Understand how scenes share data

### Steps:
1. Run the app on iPhone
2. Go to Settings screen
3. Change your name and theme
4. Tap "Save Settings"
5. Go back to Home screen
6. Check if visit count increased

### Code to Study:
```swift
// SharedDataManager.swift
var userName: String {
    get {
        return queue.sync {
            return defaults.string(forKey: Keys.userName) ?? "Guest"
        }
    }
    set {
        queue.async(flags: .barrier) {
            self.defaults.set(newValue, forKey: Keys.userName)
        }
    }
}
```

### Questions to Answer:
1. Why is `DispatchQueue` used with `.barrier`?
2. Why is `queue.sync` used for getters?
3. What would happen without thread safety?

### ✅ Expected Answers:
1. Barrier ensures exclusive write access
2. Sync ensures read completes before returning (thread-safe)
3. Race conditions, data corruption, crashes

---

## Exercise 6: Multi-Scene on iPad (If Available)

**Goal:** See multiple scenes in action

### Prerequisites:
- iPad simulator or device
- iPadOS 13+

### Steps:
1. Run the app on **iPad simulator**
2. Tap "New Window" button
3. Observe that a **new window** appears
4. In Xcode console, note the NEW scene logs
5. Try to arrange windows side by side (Split View)

### What to Observe:
```
Console should show:
🏛 [AppDelegate] Creating scene for session: <UUID-2>
🪟 [SceneDelegate:<UUID-2>] Scene will connect
🪟 [SceneDelegate:<UUID-2>] Context: Primary
🪟 [SceneDelegate:<UUID-2>] Window setup complete
🎬 [SceneManager] Registered scene: <UUID-2>
🎬 [SceneManager] Total active scenes: 2
```

### Questions to Answer:
1. How many SceneDelegate instances exist now?
2. Do both scenes share the same AppDelegate?
3. Can each scene navigate independently?
4. What happens when you close one scene?

### ✅ Expected Answers:
1. Two (one per window)
2. Yes (AppDelegate is singleton-like)
3. Yes (each has own navigation stack)
4. `sceneDidDisconnect` called, unregistered from SceneManager

---

## Exercise 7: Add Scene Restoration

**Goal:** Implement basic state restoration

### Background:
When an app with multiple scenes is terminated and reopened, iOS can restore all scenes.

### Steps:

1. **Enable restoration in SceneDelegate:**
```swift
func stateRestorationActivity(for scene: UIScene) -> NSUserActivity? {
    let activity = NSUserActivity(activityType: "com.scenelearning.restoration")
    activity.userInfo = [
        "sceneContext": sceneContext.rawValue,
        "timestamp": Date().timeIntervalSince1970
    ]
    return activity
}
```

2. **Restore state in willConnectTo:**
```swift
func scene(_ scene: UIScene, willConnectTo session: UISceneSession, 
           options connectionOptions: UIScene.ConnectionOptions) {
    
    // Check for restoration data
    if let activity = connectionOptions.userActivities.first {
        print("🪟 Restoring scene from activity")
        // Use activity.userInfo to restore state
    }
    
    // Normal setup...
}
```

3. **Test restoration:**
   - Run app on iPad
   - Create 2 scenes
   - Stop app from Xcode (simulates termination)
   - Run app again
   - Both scenes should restore

---

## Exercise 8: Add Scene Communication

**Goal:** Implement real-time communication between scenes

### Exercise:
Add a feature where changing the theme in Settings updates ALL open scenes immediately.

### Steps:

1. **In SettingsViewController, broadcast theme change:**

```swift
@objc private func themeChanged() {
    // Existing code...
    
    // Broadcast to all scenes
    SharedDataManager.shared.broadcastSceneUpdate(
        type: "themeChanged",
        info: ["theme": SharedDataManager.shared.appTheme]
    )
}
```

2. **In HomeViewController, observe the notification:**
```swift
private func setupNotificationObserver() {
    // Existing scene update observer...
    
    // Add theme observer
    NotificationCenter.default.addObserver(
        forName: .sceneUpdateNotification,
        object: nil,
        queue: .main
    ) { [weak self] notification in
        if let type = notification.userInfo?["updateType"] as? String,
           type == "themeChanged" {
            self?.applyTheme()
        }
    }
}

private func applyTheme() {
    let theme = SharedDataManager.shared.appTheme
    switch theme {
    case "Light":
        overrideUserInterfaceStyle = .light
    case "Dark":
        overrideUserInterfaceStyle = .dark
    default:
        overrideUserInterfaceStyle = .unspecified
    }
}
```

3. **Test:**
   - On iPad, open 2 scenes
   - Change theme in one scene's settings
   - Other scene should update automatically

---

## Exercise 9: Debug Scene Sessions

**Goal:** Learn to inspect and debug active scene sessions

### Steps:

1. **Add a debug view controller:**
```swift
class SceneDebugViewController: UIViewController {
    private let textView = UITextView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Scene Debug"
        view.backgroundColor = .systemBackground
        
        view.addSubview(textView)
        textView.frame = view.safeAreaLayoutGuide.layoutFrame
        textView.isEditable = false
        
        updateDebugInfo()
    }
    
    private func updateDebugInfo() {
        var info = "=== Scene Debug Info ===\n\n"
        
        let scenes = UIApplication.shared.connectedScenes
        info += "Connected Scenes: \(scenes.count)\n\n"
        
        scenes.forEach { scene in
            if let windowScene = scene as? UIWindowScene {
                info += "Scene:\n"
                info += "  ID: \(windowScene.session.persistentIdentifier?.uuidString ?? "nil")\n"
                info += "  Role: \(windowScene.session.role.rawValue)\n"
                info += "  State: \(windowScene.activationState.rawValue)\n"
                info += "  UserInfo: \(windowScene.session.userInfo ?? [:])\n\n"
            }
        }
        
        let sessions = UIApplication.shared.openSessions
        info += "Open Sessions: \(sessions.count)\n"
        sessions.forEach { session in
            info += "  Session: \(session.persistentIdentifier?.uuidString ?? "nil")\n"
        }
        
        textView.text = info
    }
}
```

2. **Add a button in HomeVC to open this debug screen**
3. **Run and inspect the output**

---

## Exercise 10: Build Custom Scene Activation

**Goal:** Programmatically create scenes with specific contexts

### Exercise:
Add buttons to create scenes with different contexts (Settings, Compact, etc.)

### Steps:

1. **In HomeViewController, add more buttons:**
```swift
private let openSettingsSceneButton: UIButton = {
    let button = UIButton(type: .system)
    button.setTitle("Open Settings Scene", for: .normal)
    return button
}()

@objc private func openSettingsSceneTapped() {
    let userActivity = NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)
    userActivity.userInfo = [
        SceneManager.UserInfoKeys.sceneContext: SceneContext.settings.rawValue
    ]
    
    let options = UIWindowScene.ActivationRequestOptions()
    UIApplication.shared.requestSceneSessionActivation(
        nil,
        userActivity: userActivity,
        options: options,
        errorHandler: { error in
            print("Failed: \(error?.localizedDescription ?? "unknown")")
        }
    )
}
```

2. **In SceneDelegate, read the context from connectionOptions:**
```swift
func scene(_ scene: UIScene, willConnectTo session: UISceneSession, 
           options connectionOptions: UIScene.ConnectionOptions) {
    
    // Try to get context from user activities
    if let activity = connectionOptions.userActivities.first,
       let contextRaw = activity.userInfo?[SceneManager.UserInfoKeys.sceneContext] as? Int,
       let context = SceneContext(rawValue: contextRaw) {
        sceneContext = context
    }
    
    // Rest of setup...
}
```

3. **Test on iPad - each button should create appropriately-configured scene**

---

## 🎓 Mastery Checklist

After completing all exercises, you should understand:

- [ ] How scenes are created and configured
- [ ] The difference between AppDelegate and SceneDelegate
- [ ] How to track active scenes
- [ ] How scenes share data
- [ ] How to communicate between scenes
- [ ] How scene restoration works
- [ ] How to debug scene sessions
- [ ] iPhone vs iPad scene behavior differences
- [ ] How to programmatically create scenes with context

---

## 📚 Further Exploration

### Advanced Topics to Research:

1. **Scene Role Optimization:**
   - How does iOS decide which scene to activate?
   - What are `UIScene.ActivationRequestOptions`?

2. **Scene Persistence:**
   - How does iOS restore scene positions on iPad?
   - What data is automatically preserved?

3. **Scene Performance:**
   - How many scenes can an app realistically support?
   - What are the memory implications?

4. **External Display Scenes:**
   - How do scenes work with external displays?
   - What is `UIWindowScene` for presentations?

5. **CarPlay Scenes:**
   - How are CarPlay scenes different?
   - What is `UICarSceneSessionRole`?

---

## 🚀 Next Steps

After mastering UIScene:

1. **Study Apple's Documentation:**
   - [UIScene Documentation](https://developer.apple.com/documentation/uikit/uiscene)
   - [Adopting Multiple Scenes](https://developer.apple.com/documentation/uikit/app_and_environment/scenes/)

2. **Explore Real-World Examples:**
   - Safari on iPad (multiple window support)
   - Notes app (independent windows)
   - Maps (scene-specific navigation)

3. **Build Your Own App:**
   - Design app architecture with scenes in mind
   - Implement custom scene contexts
   - Add scene restoration
   - Test on both iPhone and iPad

---

**🎉 Congratulations! You now have a deep understanding of UIScene architecture!**

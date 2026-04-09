# UIScene Architecture - Deep Dive Guide

## 📚 Table of Contents
1. [What is UIScene?](#what-is-uiscene)
2. [Scene Lifecycle Flow](#scene-lifecycle-flow)
3. [Architecture Components](#architecture-components)
4. [Code Walkthrough](#code-walkthrough)
5. [Multi-Scene Behavior](#multi-scene-behavior)
6. [Common Patterns](#common-patterns)
7. [Debugging Tips](#debugging-tips)

---

## What is UIScene?

### The Problem UIScene Solves

Before iOS 13, apps had **ONE window**. This worked fine until:
- iPad multitasking (Split View, Slide Over)
- Multiple windows on iPadOS
- CarPlay integration
- Need for scene restoration after app termination

**UIScene** abstracts "a unit of app UI" from the app itself.

### Key Concepts

```
UIApplication
    └── Manages the app lifecycle (ONE instance)
        └── Manages multiple UIScene instances
            └── Each UIScene has its own:
                - UIWindowScene (the scene type)
                - UIWindow (the visual content)
                - SceneDelegate (the lifecycle manager)
                - Root ViewController (the UI)
```

### Scene Types

1. **UIWindowScene** - Regular app windows (what we use)
2. **UICarScene** - CarPlay scenes (handled separately)
3. **UIWindowSceneSessionRoleApplication** - Role identifier for app scenes

---

## Scene Lifecycle Flow

### App Launch (First Time)

```
1. App Process Starts
   ↓
2. AppDelegate.application(didFinishLaunchingWithOptions)
   - Called ONCE for the entire app
   - Setup app-wide services here
   ↓
3. AppDelegate.application(_:configurationForConnecting:)
   - iOS asks: "What scene config should I use?"
   - Returns UISceneConfiguration
   - Specifies SceneDelegate class
   ↓
4. iOS Creates UIScene Instance
   - Creates UIWindowScene
   - Creates UISceneSession (tracking object)
   ↓
5. SceneDelegate.scene(_:willConnectTo:options:)
   - Called ONCE per scene creation
   - Create UIWindow here
   - Set root view controller
   - window.makeKeyAndVisible()
   ↓
6. SceneDelegate.sceneDidBecomeActive(_)
   - Scene is now visible and interactive
   - Refresh data, start animations
```

### Scene Goes to Background

```
1. User switches apps or goes home
   ↓
2. SceneDelegate.sceneWillResignActive(_)
   - Pause animations, save UI state
   ↓
3. SceneDelegate.sceneDidEnterBackground(_)
   - Save critical data
   - Scene is now in background
```

### Scene Returns to Foreground

```
1. User reopens app
   ↓
2. SceneDelegate.sceneWillEnterForeground(_)
   - Refresh stale data
   ↓
3. SceneDelegate.sceneDidBecomeActive(_)
   - Scene is visible again
```

### Scene Destruction (iPad)

```
1. User closes scene (iPad multitasking)
   ↓
2. SceneDelegate.sceneDidDisconnect(_)
   - Cleanup scene-specific resources
   ↓
3. AppDelegate.application(_:didDiscardSceneSessions:)
   - Cleanup app-level tracking
   ↓
4. Scene and SceneDelegate are deallocated
```

---

## Architecture Components

### 1. AppDelegate (`AppDelegate.swift`)

**Role:** App-wide lifecycle manager

**Responsibilities:**
- App launch setup
- Scene session configuration
- Scene session cleanup
- Push notifications (app-level)
- Background tasks (app-level)

**Key Methods:**
```swift
// Returns config for NEW scenes
func application(_ application: UIApplication,
                 configurationForConnecting session: UISceneSession,
                 options: UIScene.ConnectionOptions) -> UISceneConfiguration

// Called when scenes are destroyed
func application(_ application: UIApplication,
                 didDiscardSceneSessions sessions: Set<UISceneSession>)
```

**⚠️ Common Mistake:** Putting per-scene logic here. AppDelegate is shared across ALL scenes!

---

### 2. SceneDelegate (`SceneDelegate.swift`)

**Role:** Per-scene lifecycle and window manager

**Responsibilities:**
- Create and manage THIS scene's window
- Set root view controller
- Handle scene-specific lifecycle events
- Save/restore scene state

**Key Methods:**
```swift
// Setup window and root VC
func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
           options connectionOptions: UIScene.ConnectionOptions)

// Scene lifecycle events
func sceneDidBecomeActive(_ scene: UIScene)
func sceneWillResignActive(_ scene: UIScene)
func sceneWillEnterForeground(_ scene: UIScene)
func sceneDidEnterBackground(_ scene: UIScene)
func sceneDidDisconnect(_ scene: UIScene)
```

**💡 Key Insight:** Each scene has its OWN SceneDelegate instance. On iPad with 2 windows, there are 2 SceneDelegate objects running simultaneously!

---

### 3. SceneContext (`SceneContext.swift`)

**Role:** Custom enum defining scene roles

**Why It Exists:** iOS doesn't have built-in scene roles. You define what each scene type means.

```swift
enum SceneContext: Int {
    case primary    // Main app window
    case secondary  // Detail/split view
    case compact    // Quick access window
    case settings   // Settings window
}
```

**Usage:**
- Store in `UISceneSession.userInfo` during creation
- Read in SceneDelegate to customize behavior
- Use to determine which root VC to show

---

### 4. SceneManager (`SceneManager.swift`)

**Role:** Centralized coordinator for all active scenes

**Why It Exists:**
- Scenes need to know about each other
- Need to track active scenes
- Coordinate cross-scene operations

**Pattern:** Singleton with weak references to SceneDelegates

```swift
final class SceneManager {
    static let shared = SceneManager()
    private var activeScenes: [String: WeakSceneDelegate] = [:]
    
    func register(sceneDelegate: SceneDelegate, session: UISceneSession)
    func unregister(sceneDelegate: SceneDelegate)
    func requestNewScene(with context: SceneContext)
}
```

---

### 5. SharedDataManager (`SharedDataManager.swift`)

**Role:** Cross-scene data persistence

**Why It Exists:**
- Scenes don't share memory directly
- Need common storage for app-wide state
- Thread-safe access required (multiple scenes can read/write simultaneously)

**Implementation:**
- UserDefaults for simple data
- DispatchQueue for thread safety
- NotificationCenter for broadcasting

---

## Code Walkthrough

### Step 1: App Launch

**File:** `AppDelegate.swift`

```swift
func application(_ application: UIApplication,
                 didFinishLaunchingWithOptions launchOptions: ...) -> Bool {
    print("🏛 [AppDelegate] App launched")
    // 🎓 This is called ONCE, regardless of how many scenes exist
    return true
}
```

**What Happens Internally:**
1. iOS creates the app process
2. Calls `@main` to find AppDelegate
3. Calls `didFinishLaunchingWithOptions`
4. App is now running, but NO scenes yet!

---

### Step 2: Scene Creation Begins

**File:** `AppDelegate.swift`

```swift
func application(_ application: UIApplication,
                 configurationForConnecting session: UISceneSession,
                 options: UIScene.ConnectionOptions) -> UISceneConfiguration {
    
    let configuration = UISceneConfiguration(
        name: "Default Configuration",
        sessionRole: session.role
    )
    configuration.delegateClass = SceneDelegate.self
    return configuration
}
```

**What Happens Internally:**
1. iOS reads Info.plist scene configuration
2. Creates a `UISceneSession` (unique tracking object)
3. Asks AppDelegate: "What config should I use?"
4. AppDelegate returns configuration with SceneDelegate class
5. iOS will now instantiate SceneDelegate

**🔍 Internal Flow:**
```
Info.plist → UISceneConfiguration → SceneDelegate class → iOS instantiates
```

---

### Step 3: Scene Window Setup

**File:** `SceneDelegate.swift`

```swift
func scene(_ scene: UIScene,
           willConnectTo session: UISceneSession,
           options connectionOptions: UIScene.ConnectionOptions) {
    
    // 1. Get the window scene
    guard let windowScene = (scene as? UIWindowScene) else { return }
    
    // 2. Create window for THIS scene
    self.window = UIWindow(windowScene: windowScene)
    
    // 3. Create root view controller
    let rootVC = HomeViewController()
    let navVC = UINavigationController(rootViewController: rootVC)
    
    // 4. Set and show window
    self.window?.rootViewController = navVC
    self.window?.makeKeyAndVisible()
    
    // 5. Register with SceneManager
    SceneManager.shared.register(sceneDelegate: self, session: session)
}
```

**What Happens Internally:**
1. iOS passes the UIScene instance (already created by iOS)
2. SceneDelegate creates UIWindow and attaches to windowScene
3. Root VC hierarchy is set up
4. `makeKeyAndVisible()` tells iOS: "This window should receive events"
5. Window appears on screen

**⚠️ Critical:** Each scene gets its OWN window. Don't share windows!

---

### Step 4: Scene Becomes Active

**File:** `SceneDelegate.swift`

```swift
func sceneDidBecomeActive(_ scene: UIScene) {
    print("🪟 Scene became ACTIVE")
    SceneManager.shared.sceneDidBecomeActive(self)
}
```

**What Happens Internally:**
1. Scene is now visible on screen
2. User can interact with UI
3. Animations can start
4. Good time to refresh data

---

### Step 5: Creating Additional Scenes (iPad)

**File:** `SceneManager.swift`

```swift
func requestNewScene(with context: SceneContext) {
    // Create user activity to pass context
    let userActivity = NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)
    userActivity.userInfo = ["sceneContext": context.rawValue]
    
    // Request activation
    let options = UIWindowScene.ActivationRequestOptions()
    UIApplication.shared.requestSceneSessionActivation(
        nil,                // nil = new scene
        userActivity: userActivity,
        options: options,
        errorHandler: nil
    )
}
```

**What Happens Internally:**
1. App requests new scene from iOS
2. iOS creates NEW UIScene instance
3. iOS calls AppDelegate.configurationForConnecting AGAIN
4. iOS creates NEW SceneDelegate instance
5. iOS calls NEW SceneDelegate.willConnectTo
6. NEW scene gets its OWN window
7. Both scenes run independently

**On iPad:**
- Scene 1: Window A + SceneDelegate A + Root VC A
- Scene 2: Window B + SceneDelegate B + Root VC B
- Both share: AppDelegate (same instance)

---

## Multi-Scene Behavior

### iPhone vs iPad

| Feature | iPhone | iPad |
|---------|--------|------|
| Max Scenes | 1 | Multiple |
| `requestSceneSessionActivation` | No-op | Creates new window |
| Connected Scenes | 1 | 2+ |
| Scene Disconnection | Never | User can close |

### Scene Independence

Each scene has:
- ✅ Its own window
- ✅ Its own SceneDelegate
- ✅ Its own navigation stack
- ✅ Its own view controller hierarchy
- ✅ Its own runloop

Scenes share:
- ✅ Same AppDelegate instance
- ✅ Same process memory
- ✅ Same UserDefaults/files
- ✅ Same singletons (SceneManager, SharedDataManager)

---

## Common Patterns

### Pattern 1: Scene Context Passing

```swift
// When creating scene
let userActivity = NSUserActivity(...)
userActivity.userInfo = ["sceneContext": SceneContext.secondary.rawValue]

// When reading in SceneDelegate
if let contextRaw = session.userInfo?["sceneContext"] as? Int {
    let context = SceneContext(rawValue: contextRaw)
}
```

### Pattern 2: Scene Registration

```swift
// In SceneDelegate.willConnectTo
SceneManager.shared.register(sceneDelegate: self, session: session)

// In SceneDelegate.disconnect
SceneManager.shared.unregister(sceneDelegate: self)
```

### Pattern 3: Cross-Scene Communication

```swift
// Broadcast
NotificationCenter.default.post(name: .sceneUpdate, object: nil)

// Observe (in each scene's VC)
NotificationCenter.default.addObserver(forName: .sceneUpdate, ...)
```

### Pattern 4: State Restoration

```swift
// Save state in SceneDelegate
func stateRestorationActivity(for scene: UIScene) -> NSUserActivity? {
    let activity = NSUserActivity(...)
    activity.userInfo = ["restorationData": ...]
    return activity
}

// Restore in willConnectTo
if let activity = connectionOptions.userActivities.first {
    // Restore state from activity.userInfo
}
```

---

## Debugging Tips

### 1. Log Scene Identifiers

```swift
let sceneID = view.window?.windowScene?.session.persistentIdentifier?.uuidString
print("Scene: \(sceneID?.prefix(8) ?? "unknown")")
```

### 2. Count Active Scenes

```swift
let count = UIApplication.shared.connectedScenes.count
print("Active scenes: \(count)")
```

### 3. Inspect Scene Sessions

```swift
UIApplication.shared.openSessions.forEach { session in
    print("Session: \(session.persistentIdentifier)")
    print("Role: \(session.role)")
    print("Info: \(session.userInfo)")
}
```

### 4. Console Logging Strategy

Prefix all logs with scene identifier:
```
🏛 [AppDelegate] ...
🪟 [SceneDelegate:abcd1234] ...
📱 [HomeVC:abcd1234] ...
🎬 [SceneManager] ...
💾 [SharedDataManager] ...
```

---

## Testing Checklist

### On iPhone:
- [ ] App launches and shows HomeViewController
- [ ] Navigation to Details works
- [ ] Settings save and persist
- [ ] "New Window" button shows alert (expected)

### On iPad:
- [ ] App launches normally
- [ ] "New Window" button creates second window
- [ ] Each window has independent navigation
- [ ] Closing a window triggers disconnect
- [ ] Settings in one window affect the other

### Scene Restoration:
- [ ] Open multiple scenes
- [ ] Kill app from Xcode
- [ ] Reopen app - scenes should restore
- [ ] Each scene should have previous state

---

## Summary

### Key Takeaways

1. **AppDelegate** = App lifecycle (ONE instance)
2. **SceneDelegate** = Per-scene lifecycle (ONE instance per scene)
3. **UIScene** = iOS's abstraction for "a unit of UI"
4. **UIWindowScene** = Scenes that manage windows
5. **Scenes are independent** = Each has own window, VCs, state
6. **Scenes share process** = Same memory, singletons, files
7. **iPhone = 1 scene, iPad = multiple scenes**

### Architecture Flow

```
User Opens App
    ↓
AppDelegate launches (once)
    ↓
iOS creates UIScene
    ↓
SceneDelegate sets up window
    ↓
Root VC shows UI
    ↓
User interacts with scene
    ↓
[On iPad] User creates second scene
    ↓
iOS creates NEW UIScene
    ↓
NEW SceneDelegate created
    ↓
NEW scene runs independently
    ↓
Both scenes share AppDelegate
Both scenes share singletons
Both scenes share files/UserDefaults
```

---

**🎓 You now understand UIScene architecture!** 

The key insight: **Scenes are independent UI units managed by iOS, each with their own lifecycle, but sharing the same app process.**

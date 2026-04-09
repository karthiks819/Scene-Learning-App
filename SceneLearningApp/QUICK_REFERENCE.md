# UIScene Quick Reference

## 🚀 Setup Steps

### 1. Create Project
```
Xcode → New Project → iOS → App
Interface: Storyboard (we create VCs programmatically)
Language: Swift
✓ Use UIKit App Delegate
```

### 2. Info.plist Configuration
```xml
<key>UIApplicationSceneManifest</key>
<dict>
    <key>UIApplicationSupportsMultipleScenes</key>
    <true/>
    <key>UISceneConfigurations</key>
    <dict>
        <key>UIWindowSceneSessionRoleApplication</key>
        <array>
            <dict>
                <key>UISceneConfigurationName</key>
                <string>Default Configuration</string>
                <key>UISceneDelegateClassName</key>
                <string>$(PRODUCT_MODULE_NAME).SceneDelegate</string>
            </dict>
        </array>
    </dict>
</dict>
```

### 3. File Structure
```
SceneLearningApp/
├── AppDelegate.swift           # App-wide lifecycle
├── SceneDelegate.swift         # Per-scene lifecycle
├── SceneContext.swift          # Scene role enum
├── SceneManager.swift          # Scene coordinator
├── SharedDataManager.swift     # Cross-scene data
├── ViewControllers/
│   ├── HomeViewController.swift
│   ├── DetailViewController.swift
│   └── SettingsViewController.swift
└── Info.plist
```

---

## 🎯 Key APIs

### Create New Scene
```swift
let userActivity = NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)
userActivity.userInfo = ["key": "value"]

let options = UIWindowScene.ActivationRequestOptions()
UIApplication.shared.requestSceneSessionActivation(
    nil, userActivity: userActivity, 
    options: options, errorHandler: nil
)
```

### Get Current Scene
```swift
let scene = view.window?.windowScene
let session = scene?.session
let identifier = session?.persistentIdentifier
```

### List All Active Scenes
```swift
let scenes = UIApplication.shared.connectedScenes
scenes.forEach { scene in
    print(scene.session.persistentIdentifier)
}
```

### Scene Lifecycle Methods
```swift
// AppDelegate (app-wide)
application(_:configurationForConnecting:options:)
application(_:didDiscardSceneSessions:)

// SceneDelegate (per-scene)
scene(_:willConnectTo:options:)
sceneDidBecomeActive(_:)
sceneWillResignActive(_:)
sceneWillEnterForeground(_:)
sceneDidEnterBackground(_:)
sceneDidDisconnect(_:)
```

---

## 📋 Code Annotations Legend

- `🎓 LEARNING:` - Key concept explanation
- `🔍 INTERNAL:` - How iOS handles this internally  
- `💡 PATTERN:` - Best practice being demonstrated
- `⚠️ IMPORTANT:` - Critical understanding point

---

## ⚡ Common Issues

### Scene Not Creating
**Problem:** `requestSceneSessionActivation` does nothing
**Solution:** Only works on iPad. iPhone supports 1 scene only.

### Scene State Not Shared
**Problem:** Each scene has separate state
**Solution:** Use SharedDataManager (UserDefaults + thread safety)

### Window Not Showing
**Problem:** Scene connects but no UI appears
**Solution:** Ensure `window.makeKeyAndVisible()` is called

### Scene Identifier Nil
**Problem:** `persistentIdentifier` is nil
**Solution:** Only available after scene is fully created

---

## 🧪 Testing Commands

### Console Logs
Run app and watch Xcode console for:
```
🏛 [AppDelegate] ...
🪟 [SceneDelegate:xxxx] ...
📱 [HomeVC:xxxx] ...
🎬 [SceneManager] ...
💾 [SharedDataManager] ...
```

### Scene Count
Add breakpoint and run:
```swift
po UIApplication.shared.connectedScenes.count
```

### Scene Sessions
```swift
po UIApplication.shared.openSessions
```

---

## 📱 iPhone vs iPad Behavior

| Feature | iPhone | iPad |
|---------|--------|------|
| Scenes Allowed | 1 | Multiple |
| New Scene Request | Ignored | Creates window |
| User Can Close Scene | No | Yes |
| Scene Restoration | N/A | Yes |

---

## 🎓 Learning Path

1. **Start:** Run on iPhone, understand single scene
2. **Next:** Run on iPad, create multiple scenes
3. **Deep Dive:** Read ARCHITECTURE_GUIDE.md
4. **Experiment:** Add new scene contexts
5. **Master:** Implement state restoration

---

**Files to Study (in order):**
1. `AppDelegate.swift` - App lifecycle
2. `SceneDelegate.swift` - Scene lifecycle
3. `SceneManager.swift` - Coordination
4. `HomeViewController.swift` - Usage example
5. `SharedDataManager.swift` - Cross-scene data

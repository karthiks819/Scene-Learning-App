# UIScene Visual Architecture Diagram

## 1. App Structure Overview

```
┌─────────────────────────────────────────────────────────┐
│                    UIApplication                         │
│  (Single instance, manages the entire app)               │
│                                                          │
│  ┌───────────────────────────────────────────────────┐  │
│  │              AppDelegate                           │  │
│  │  • App-wide lifecycle                               │  │
│  │  • Scene session configuration                     │  │
│  │  • Push notifications                              │  │
│  │  • Background tasks                                │  │
│  └───────────────────────────────────────────────────┘  │
│                          ↓                                │
│         Manages Multiple UIScene Instances               │
│                          ↓                                │
│  ┌─────────────────┐    ┌─────────────────┐            │
│  │   UIScene 1     │    │   UIScene 2     │  (iPad)   │
│  │  UIWindowScene  │    │  UIWindowScene  │            │
│  │       ↓         │    │       ↓         │            │
│  │  SceneDelegate  │    │  SceneDelegate  │            │
│  │       ↓         │    │       ↓         │            │
│  │    UIWindow     │    │    UIWindow     │            │
│  │       ↓         │    │       ↓         │            │
│  │  Root VC        │    │  Root VC        │            │
│  │  (HomeVC)       │    │  (HomeVC)       │            │
│  └─────────────────┘    └─────────────────┘            │
└─────────────────────────────────────────────────────────┘
```

---

## 2. Scene Creation Flow (Step by Step)

```
USER TAPS APP ICON
        ↓
┌─────────────────────────────────────────────────┐
│ Step 1: App Process Starts                      │
│  • iOS creates app process                       │
│  • Finds @main AppDelegate                       │
└─────────────────────────────────────────────────┘
        ↓
┌─────────────────────────────────────────────────┐
│ Step 2: AppDelegate.didFinishLaunching          │
│  • Called ONCE (app-wide)                        │
│  • Setup app services                            │
│  • Return true                                   │
└─────────────────────────────────────────────────┘
        ↓
┌─────────────────────────────────────────────────┐
│ Step 3: iOS Creates UISceneSession              │
│  • Unique identifier (UUID)                      │
│  • Tracks this scene across launches             │
│  • Contains userInfo dictionary                  │
└─────────────────────────────────────────────────┘
        ↓
┌─────────────────────────────────────────────────┐
│ Step 4: AppDelegate.configurationForConnecting   │
│  • iOS asks: "What config for this scene?"       │
│  • Returns UISceneConfiguration                  │
│  • Specifies SceneDelegate class                 │
└─────────────────────────────────────────────────┘
        ↓
┌─────────────────────────────────────────────────┐
│ Step 5: iOS Creates UIScene                     │
│  • Creates UIWindowScene instance                │
│  • Creates SceneDelegate instance                │
│  • Scene is not yet visible                      │
└─────────────────────────────────────────────────┘
        ↓
┌─────────────────────────────────────────────────┐
│ Step 6: SceneDelegate.scene(willConnectTo:)     │
│  • Create UIWindow with windowScene              │
│  • Set root view controller                      │
│  • window.makeKeyAndVisible()                    │
│  • Register with SceneManager                    │
└─────────────────────────────────────────────────┘
        ↓
┌─────────────────────────────────────────────────┐
│ Step 7: SceneDelegate.sceneDidBecomeActive       │
│  • Scene is now visible                          │
│  • User can interact                             │
│  • Refresh data, start animations                │
└─────────────────────────────────────────────────┘
        ↓
              APP IS NOW RUNNING
```

---

## 3. Multi-Scene Architecture (iPad)

```
┌────────────────────────────────────────────────────────────┐
│                      iPad Screen                            │
│                                                             │
│  ┌──────────────────────┐    ┌──────────────────────┐     │
│  │    Scene 1           │    │    Scene 2           │     │
│  │  (Split View Left)   │    │  (Split View Right)  │     │
│  │                       │    │                       │     │
│  │  ┌─────────────────┐ │    │  ┌─────────────────┐ │     │
│  │  │  UIWindow 1     │ │    │  │  UIWindow 2     │ │     │
│  │  │       ↓         │ │    │  │       ↓         │ │     │
│  │  │  SceneDel 1     │ │    │  │  SceneDel 2     │ │     │
│  │  │       ↓         │ │    │  │       ↓         │ │     │
│  │  │  NavController  │ │    │  │  NavController  │ │     │
│  │  │       ↓         │ │    │  │       ↓         │ │     │
│  │  │  HomeVC         │ │    │  │  SettingsVC     │ │     │
│  │  └─────────────────┘ │    │  └─────────────────┘ │     │
│  └──────────────────────┘    └──────────────────────┘     │
│                          ↕ Share                           │
│  ┌──────────────────────────────────────────────────┐    │
│  │              AppDelegate (SAME instance)          │    │
│  │              SceneManager (SAME instance)         │    │
│  │              SharedDataManager (SAME instance)    │    │
│  └──────────────────────────────────────────────────┘    │
└────────────────────────────────────────────────────────────┘

Key Points:
• Each scene has SEPARATE: Window, SceneDelegate, VCs
• All scenes SHARE: AppDelegate, Singletons, Files
• Scenes run INDEPENDENTLY but in SAME process
```

---

## 4. Scene Lifecycle States

```
                    App Launch
                       ↓
              ┌───────────────────┐
              │  willConnectTo     │ ← Scene is created
              │  (Setup window)    │
              └─────────┬─────────┘
                        ↓
              ┌───────────────────┐
              │ sceneDidBecomeActive│ ← Scene is visible
              └─────────┬─────────┘
                        ↓
              ┌───────────────────┐
              │   ACTIVE STATE    │ ← User interacting
              └─────────┬─────────┘
                    ↙       ↘
      App goes BG         App stays
          ↓               active
┌───────────────────┐
│willResignActive   │
└─────────┬─────────┘
          ↓
┌───────────────────┐
│ didEnterBackground │ ← Scene in background
└─────────┬─────────┘
          ↓
    ↙         ↘
  Return    Scene
  to FG     closed
   ↓         ↓
┌─────┐   ┌──────────────┐
│will │   │didDisconnect │
│enter│   └──────────────┘
│FG   │
└──┬──┘
   ↓
┌──────────┐
│didBecome │
│Active    │ ← Back to active
└──────────┘
```

---

## 5. Data Flow Between Scenes

```
┌────────────────────────────────────────────────────────┐
│                    Scene A                              │
│                                                         │
│  User changes setting                                   │
│       ↓                                                  │
│  SettingsViewController.saveSettings()                 │
│       ↓                                                  │
│  SharedDataManager.shared.userName = "John"            │
│       ↓                                                  │
│  • Writes to UserDefaults                               │
│  • Broadcasts notification                              │
└────────────────────────┬───────────────────────────────┘
                         ↓
              ┌──────────────────────┐
              │  SharedDataManager    │
              │  • UserDefaults       │
              │  • NotificationCenter │
              │  • Thread-safe queue  │
              └──────────┬───────────┘
                         ↓
        ┌────────────────┴────────────────┐
        ↓                                 ↓
┌───────────────────┐          ┌───────────────────┐
│    Scene A        │          │    Scene B        │
│  (Observes)       │          │  (Observes)       │
│                   │          │                   │
│  Receives notif   │          │  Receives notif   │
│       ↓           │          │       ↓           │
│  Updates UI       │          │  Updates UI       │
└───────────────────┘          └───────────────────┘

Data Flow Pattern:
Scene → SharedDataManager → All Scenes (via notifications)
```

---

## 6. Scene Activation Request Flow

```
User Taps "New Window" Button
           ↓
┌─────────────────────────────────────────┐
│ HomeViewController.newWindowTapped()    │
│  • Calls SceneManager.requestNewScene() │
└────────────────┬────────────────────────┘
                 ↓
┌─────────────────────────────────────────┐
│ SceneManager.requestNewScene()          │
│  • Creates NSUserActivity with context  │
│  • Calls requestSceneSessionActivation  │
└────────────────┬────────────────────────┘
                 ↓
         iOS System
                 ↓
    ┌────────────┴────────────┐
    ↓                         ↓
 iPhone                   iPad
 (No-op)              Creates new scene
                           ↓
              ┌────────────────────────────┐
              │ AppDelegate.configuration   │
              │ ForConnecting called AGAIN  │
              └─────────────┬──────────────┘
                            ↓
              ┌────────────────────────────┐
              │ NEW SceneDelegate created   │
              │ NEW window created          │
              │ NEW scene appears           │
              └────────────────────────────┘
```

---

## 7. Memory & Instance Diagram

```
┌──────────────────────────────────────────────────────────┐
│                    Memory Layout                          │
│                                                          │
│  ┌────────────────────────────────────────────────────┐ │
│  │  Singleton Instances (Shared)                       │ │
│  │  • AppDelegate (1 instance)                         │ │
│  │  • SceneManager.shared (1 instance)                 │ │
│  │  • SharedDataManager.shared (1 instance)            │ │
│  └────────────────────────────────────────────────────┘ │
│                          ↓                               │
│  ┌────────────────────────────────────────────────────┐ │
│  │  Scene 1 Instances                                  │ │
│  │  • UIScene (iOS-managed)                           │ │
│  │  • SceneDelegate (strong ref to window)            │ │
│  │  • UIWindow (strong ref to root VC)                │ │
│  │  • UINavigationController                          │ │
│  │  • HomeViewController                              │ │
│  └────────────────────────────────────────────────────┘ │
│                                                          │
│  ┌────────────────────────────────────────────────────┐ │
│  │  Scene 2 Instances (iPad only)                      │ │
│  │  • UIScene (iOS-managed)                           │ │
│  │  • SceneDelegate (strong ref to window)            │ │
│  │  • UIWindow (strong ref to root VC)                │ │
│  │  • UINavigationController                          │ │
│  │  • SettingsViewController                          │ │
│  └────────────────────────────────────────────────────┘ │
│                                                          │
│  SceneManager.activeScenes:                              │
│    → Weak references to SceneDelegate 1                  │
│    → Weak references to SceneDelegate 2                  │
└──────────────────────────────────────────────────────────┘

Key: 
• Singletons = 1 instance shared across all scenes
• Scene-specific = 1 instance PER scene
• Weak refs = Avoid retain cycles
```

---

## 8. Info.plist → Code Mapping

```
Info.plist
    ↓
<key>UIApplicationSceneManifest</key>
<dict>
    <key>UIApplicationSupportsMultipleScenes</key>
    <true/>  ← Allows multiple scenes (iPad)
    
    <key>UISceneConfigurations</key>
    <dict>
        <key>UIWindowSceneSessionRoleApplication</key>
        <array>
            <dict>
                <key>UISceneConfigurationName</key>
                <string>Default Configuration</string>
                ↑
                Used in AppDelegate:
                UISceneConfiguration(name: "Default Configuration", ...)
                
                <key>UISceneDelegateClassName</key>
                <string>$(PRODUCT_MODULE_NAME).SceneDelegate</string>
                ↑
                Tells iOS which SceneDelegate class to use
            </dict>
        </array>
    </dict>
</dict>
```

---

## 9. Scene Restoration Flow

```
App with 2 scenes running
        ↓
User force-quits app
        ↓
iOS saves scene sessions
  • Session 1 ID: XXXX
  • Session 2 ID: YYYY
        ↓
User reopens app
        ↓
iOS restores BOTH sessions
  ↓                       ↓
Scene 1 recreates    Scene 2 recreates
  • willConnectTo      • willConnectTo
  • Restore state      • Restore state
  • from userInfo      • from userInfo
        ↓
Both scenes visible again
```

---

**🎓 Study these diagrams alongside the code to understand UIScene architecture!**

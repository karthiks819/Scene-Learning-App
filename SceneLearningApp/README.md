# UIScene Deep Dive - Learning Project

## 📱 Project Overview
This project demonstrates **UIScene** architecture in iOS, showing how multiple scenes work, how they're managed, and how to implement scene-based behavior.

## 🎯 What You'll Learn

### Core Concepts
1. **What is UIScene?** - Understanding the scene lifecycle
2. **SceneDelegate** - How scenes are created and managed
3. **Multiple Windows** - Supporting multiple scenes simultaneously
4. **Scene Configuration** - Info.plist and UIApplicationDelegate setup
5. **Scene Communication** - How scenes share data and communicate
6. **Scene Activation** - Programmatically creating new scenes
7. **Scene Contexts** - Different UI based on scene type/role

## 📂 Project Structure

```
SceneLearningApp/
├── AppDelegate.swift              # App-level lifecycle & scene management
├── SceneDelegate.swift            # Per-scene lifecycle & window setup
├── SceneContext.swift             # Scene role/type enumeration
├── SceneManager.swift             # Centralized scene coordination
├── SharedDataManager.swift        # Cross-scene data sharing
├── ViewControllers/
│   ├── HomeViewController.swift   # Main scene entry point
│   ├── DetailViewController.swift # Secondary scene example
│   ├── SettingsViewController.swift # Independent scene
│   └── SceneInfoViewController.swift # Debug/learning view
├── Views/
│   ├── SceneStatusView.swift      # Reusable scene status indicator
│   └── ContextCardView.swift      # Scene context display card
└── Utilities/
    └── SceneLogger.swift          # Lifecycle event logging
```

## 🚀 How to Run in Xcode

### Quick Start (30 seconds)

1. **Open the project:**
   ```bash
   open /Users/karthik.solleti/Desktop/swiftUI/SceneLearningApp/SceneLearningApp.xcodeproj
   ```
   
   OR double-click `SceneLearningApp.xcodeproj` in Finder

2. **Select a simulator:**
   - Top bar → Choose simulator (e.g., "iPhone 15")

3. **Run the app:**
   - Click the ▶️ Run button (or press `Cmd+R`)

4. **Watch the console:**
   - Xcode → Debug Area → Activate Console (or `Cmd+Shift+Y`)
   - You'll see detailed scene lifecycle logs

### What You'll See

**iPhone Simulator:**
- App launches with Home screen
- Console shows scene lifecycle logs
- Navigate through buttons to explore

**Console Output Example:**
```
🏛 [AppDelegate] App launched
🏛 [AppDelegate] Creating scene for session: ABCD1234-...
🪟 [SceneDelegate:ABCD1234] Scene will connect
🪟 [SceneDelegate:ABCD1234] Context: Primary
🪟 [SceneDelegate:ABCD1234] Window setup complete - Context: Primary
🎬 [SceneManager] Registered scene: ABCD1234-...
🪟 [SceneDelegate:ABCD1234] Scene became ACTIVE
📱 [HomeVC:ABCD1234] viewDidLoad
```

### Troubleshooting

**Build fails?**
- Clean build folder: `Cmd+Shift+K`
- Delete derived data: `Cmd+Option+Shift+K`
- Rebuild

**No console logs?**
- Show debug area: `Cmd+Shift+Y`
- Make sure you're running (not just building)

---

## 🚀 How to Build (Manual Setup)

### Step 1: Create the Project
1. Open Xcode → New Project → iOS → App
2. Choose **UIKit App Delegate** (NOT SwiftUI)
3. Name it: `SceneLearningApp`
4. Set Interface to **Storyboard** (we'll create programmatically)
5. Set Language to **Swift**

### Step 2: Configure Info.plist
Add scene configuration (usually auto-generated):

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

### Step 3: Implement Files
Copy each file from this project into your Xcode project.

## 📖 Architecture Walkthrough

### 1️⃣ **AppDelegate** - The Orchestrator
```
Responsibility: App-level lifecycle, scene session management
```

**Key Methods:**
- `application(_:configurationForConnecting:)` - Configures new scenes
- `application(_:didDiscardSceneSessions:)` - Cleans up old scenes
- **Think of this as**: The manager that decides what happens when NEW scenes are created

### 2️⃣ **SceneDelegate** - The Per-Scene Manager
```
Responsibility: Individual scene window setup & lifecycle
```

**Key Methods:**
- `scene(_:willConnectTo:options:)` - Sets up window & root VC for THIS scene
- `sceneDidBecomeActive(_:)` - Scene is now visible/interactive
- `sceneWillResignActive(_:)` - Scene is about to go to background
- **Think of this as**: Each scene has its own SceneDelegate instance managing its window

### 3️⃣ **SceneContext** - The Scene Identity
```
Responsibility: Defines what "type" or "role" a scene plays
```

This is YOUR custom enum that categorizes scenes:
- `.primary` - Main app window
- `.secondary` - Detail/split view
- `.compact` - Minimal/quick view
- Allows different behavior per scene type

### 4️⃣ **SceneManager** - The Coordinator
```
Responsibility: Centralized tracking of all active scenes
```

- Maintains weak references to all SceneDelegates
- Provides methods to activate/create scenes
- Coordinates cross-scene operations

### 5️⃣ **SharedDataManager** - Cross-Scene Data
```
Responsibility: Data persistence across scenes
```

- Uses UserDefaults/FileManager for shared state
- Scene-specific data vs global data
- Demonstrates how scenes share information

## 🔍 Deep Dive: How UIScene Works Internally

### Scene Lifecycle Flow

```
App Launch
    ↓
AppDelegate.application(didFinishLaunchingWithOptions:)
    ↓
AppDelegate.application(_:configurationForConnecting:)
    ↓
[Creates Scene Instance]
    ↓
SceneDelegate.scene(_:willConnectTo:options:)
    ↓
[Window Setup + Root VC Assignment]
    ↓
SceneDelegate.sceneDidBecomeActive(_:)
    ↓
[Scene is Now Visible]
```

### Multiple Scenes in Action

When user creates a new scene (e.g., iPad multitasking):

```
1. User requests new scene (system or app-triggered)
2. iOS calls AppDelegate.configurationForConnecting
3. iOS creates NEW SceneDelegate instance
4. iOS calls NEW SceneDelegate.willConnectTo
5. NEW scene gets its own Window & Root VC
6. Both scenes run INDEPENDENTLY
```

**Key Insight**: Each SceneDelegate is a SEPARATE instance with its own window, 
but they share the SAME AppDelegate instance.

### Scene Communication Pattern

```
Scene A → SharedDataManager → Scene B
         (Persistence/Notifications)
```

Scenes DON'T directly communicate. Instead:
1. Use SharedDataManager (UserDefaults, files, singletons)
2. Use NotificationCenter for events
3. Use scene session metadata for activation context

## 🎓 Example Scenarios to Explore

### Scenario 1: Single Scene (iPhone)
- Normal app behavior
- One SceneDelegate instance
- One window

### Scenario 2: Multiple Scenes (iPad)
- Split View / Slide Over
- Two SceneDelegate instances
- Two windows, independent lifecycles

### Scenario 3: Scene Restoration
- App terminated while multiple scenes open
- Re-launch restores all scenes
- Each scene gets its previous state back

### Scenario 4: Scene Roles
- Primary scene: Full feature set
- Secondary scene: Compact/quick view
- Different root VCs based on scene context

## 🛠 Key Concepts to Understand

### 1. Scene Sessions
- `UISceneSession` = iOS's tracking object for each scene
- Persists across app launches
- Contains restoration info

### 2. Window Scene
- `UIWindowScene` = A scene that manages windows
- Different from CarPlay scenes, etc.
- Each has its own coordinate space

### 3. Scene Activation
- `requestSceneSessionActivation()` = Programmatically create/activate scene
- Pass options dictionary for context
- Used for "Open in New Window" features

### 4. Scene Disconnection
- User can close scenes (iPad)
- System can discard scenes (memory pressure)
- Cleanup happens in `sceneDidDisconnect`

## 📝 Code Annotations

Throughout the code, you'll find:
- `// 🎓 LEARNING:` = Key concept explanation
- `// 🔍 INTERNAL:` = How iOS handles this internally
- `// 💡 PATTERN:` = Best practice being demonstrated
- `// ⚠️ IMPORTANT:` = Critical understanding point

## 🧪 Testing This Project

### On iPhone Simulator:
1. Run the app
2. Navigate through Home → Detail → Settings
3. Go to Scene Info to see current scene details
4. Observe console logs for lifecycle events

### On iPad Simulator:
1. Run the app
2. Use multitasking to create second instance
3. Observe TWO SceneDelegate instances in console
4. See how each scene has independent state

### Console Logging:
- Open Debug Area in Xcode
- Watch scene lifecycle events in real-time
- Each log is prefixed with scene identifier

## 🚨 Common Pitfalls

1. ❌ **Assuming one SceneDelegate** - iPad can have many!
2. ❌ **Storing global state in SceneDelegate** - Use shared manager instead
3. ❌ **Forgetting scene restoration** - Users expect state persistence
4. ❌ **Mixing AppDelegate and SceneDelegate concerns** - Keep them separate

## ✅ Best Practices

1. ✅ **AppDelegate** = App-wide logic, scene session management
2. ✅ **SceneDelegate** = Per-scene window setup, lifecycle
3. ✅ **Shared State** = Use dedicated manager classes
4. ✅ **Scene Identification** = Use session userInfo or custom context
5. ✅ **Logging** = Prefix logs with scene ID for debugging

---

**Next Step**: Implement the files and run the app. The code is heavily 
commented with learning annotations to help you understand each concept.

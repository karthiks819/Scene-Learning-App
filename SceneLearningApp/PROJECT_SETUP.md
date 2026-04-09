# SceneLearningApp - Project Setup Guide

## 📦 What's Included

This is a **complete educational project** for learning UIScene architecture in iOS/UIKit.

### Project Files

```
SceneLearningApp/
│
├── 📘 Documentation
│   ├── README.md                    # Project overview and concepts
│   ├── ARCHITECTURE_GUIDE.md        # Deep dive into UIScene internals
│   ├── ARCHITECTURE_DIAGRAM.md      # Visual architecture diagrams
│   ├── QUICK_REFERENCE.md           # Quick API reference
│   ├── LEARNING_EXERCISES.md        # Hands-on exercises
│   └── PROJECT_SETUP.md             # This file
│
└── 💻 Source Code
    └── SceneLearningApp/
        ├── AppDelegate.swift           # App-wide lifecycle
        ├── SceneDelegate.swift         # Per-scene lifecycle
        ├── SceneContext.swift          # Scene role enumeration
        ├── SceneManager.swift          # Scene coordinator
        ├── SharedDataManager.swift     # Cross-scene data
        ├── Info.plist                  # Scene configuration
        └── ViewControllers/
            ├── HomeViewController.swift       # Main screen
            ├── DetailViewController.swift     # Detail screen
            └── SettingsViewController.swift   # Settings screen
```

---

## 🚀 How to Use This Project

### Option 1: Create New Xcode Project (Recommended)

This helps you understand the setup process:

1. **Create Xcode Project:**
   ```
   Xcode → File → New → Project
   Platform: iOS
   Template: App
   Click "Next"
   ```

2. **Configure Project:**
   ```
   Product Name: SceneLearningApp
   Interface: Storyboard
   Language: Swift
   ✓ Use UIKit App Delegate (IMPORTANT!)
   Click "Next" and save
   ```

3. **Copy Source Files:**
   - Delete auto-generated `ViewController.swift`
   - Copy all `.swift` files from this project into your Xcode project
   - Copy `Info.plist` configuration
   - Ensure files are in the correct target

4. **Verify Setup:**
   - Build (Cmd+B) - should compile without errors
   - Run on iPhone simulator
   - Check console for lifecycle logs

### Option 2: Study Files In Place

Just read through the source files and documentation without building:
- Start with `README.md` for concepts
- Read `ARCHITECTURE_GUIDE.md` for deep dive
- Study code files in order listed below
- Complete exercises in `LEARNING_EXERCISES.md`

---

## 📖 Recommended Learning Path

### Phase 1: Foundation (1-2 hours)

**Read:**
1. `README.md` - Overview and core concepts
2. `QUICK_REFERENCE.md` - Key APIs and patterns

**Study Code:**
1. `AppDelegate.swift` - Understand app-wide lifecycle
2. `SceneDelegate.swift` - Understand per-scene lifecycle

**Goal:** Understand the basic scene lifecycle flow

---

### Phase 2: Deep Dive (2-3 hours)

**Read:**
1. `ARCHITECTURE_GUIDE.md` - Complete architecture explanation
2. `ARCHITECTURE_DIAGRAM.md` - Visual diagrams

**Study Code:**
1. `SceneManager.swift` - Scene coordination pattern
2. `SharedDataManager.swift` - Cross-scene data sharing
3. `SceneContext.swift` - Scene role definition

**Goal:** Understand how scenes are managed and communicate

---

### Phase 3: Hands-On (3-4 hours)

**Do:**
1. Complete exercises 1-5 in `LEARNING_EXERCISES.md`
2. Build and run the project
3. Add your own modifications

**Goal:** Practical experience with scenes

---

### Phase 4: Advanced (2-3 hours)

**Do:**
1. Complete exercises 6-10 in `LEARNING_EXERCISES.md`
2. Test on iPad (simulator or device)
3. Implement scene restoration

**Goal:** Master multi-scene behavior

---

## 🎯 Key Files to Study (In Order)

| Order | File | What You'll Learn | Time |
|-------|------|-------------------|------|
| 1 | `AppDelegate.swift` | App-wide lifecycle | 15 min |
| 2 | `SceneDelegate.swift` | Per-scene lifecycle | 20 min |
| 3 | `SceneContext.swift` | Scene roles | 10 min |
| 4 | `SceneManager.swift` | Scene coordination | 25 min |
| 5 | `SharedDataManager.swift` | Cross-scene data | 20 min |
| 6 | `HomeViewController.swift` | Usage example | 20 min |
| 7 | `DetailViewController.swift` | Secondary VC | 15 min |
| 8 | `SettingsViewController.swift` | Settings scene | 20 min |

---

## ⚙️ Info.plist Configuration

The project includes the required scene configuration in `Info.plist`:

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

**If creating project manually:**
1. Open `Info.plist` in Xcode
2. Add "Application Scene Manifest" entry
3. Enable "Supports Multiple Scenes"
4. Configure Scene Delegate class name

---

## 🔍 Understanding the Console Logs

When you run the app, you'll see detailed lifecycle logs:

```
🏛 [AppDelegate] - App-wide events
🪟 [SceneDelegate:xxxxxxxx] - Per-scene events (xxxxxxxx = scene ID prefix)
📱 [HomeVC:xxxxxxxx] - View controller events
🎬 [SceneManager] - Scene coordination events
💾 [SharedDataManager] - Data persistence events
```

**Example startup sequence:**
```
🏛 [AppDelegate] App launched
🏛 [AppDelegate] Creating scene for session: ABCD1234-...
🪟 [SceneDelegate:ABCD1234] Scene will connect
🪟 [SceneDelegate:ABCD1234] Context: Primary
🪟 [SceneDelegate:ABCD1234] Created root VC: HomeViewController
🪟 [SceneDelegate:ABCD1234] Window setup complete - Context: Primary
🎬 [SceneManager] Registered scene: ABCD1234-...
🪟 [SceneDelegate:ABCD1234] Scene became ACTIVE
📱 [HomeVC:ABCD1234] viewDidLoad
```

---

## 🧪 Testing on Different Devices

### iPhone Simulator
- Shows single scene behavior
- "New Window" button will show alert (expected)
- Good for understanding basic lifecycle

### iPad Simulator
- Shows multi-scene behavior
- "New Window" button creates actual new window
- Can arrange windows side by side
- Best for learning multi-scene concepts

### How to Test Multi-Scene on iPad Simulator:
1. Run the app
2. Tap "New Window" button
3. A new instance should appear
4. Use Stage Manager or Split View to see both

---

## 🐛 Troubleshooting

### Build Errors

**Problem:** "Cannot find SceneDelegate in scope"
**Solution:** Ensure all files are added to the target

**Problem:** Info.plist scene configuration missing
**Solution:** Copy Info.plist from this project

**Problem:** App crashes on launch
**Solution:** Verify `@main` attribute is on AppDelegate

### Runtime Issues

**Problem:** No console logs
**Solution:** Check Xcode Debug Area is visible (Cmd+Shift+Y)

**Problem:** Scene not creating on iPad
**Solution:** Check Info.plist has `UIApplicationSupportsMultipleScenes = true`

**Problem:** Window not showing
**Solution:** Ensure `window.makeKeyAndVisible()` is called in SceneDelegate

---

## 📝 Code Annotations

All code files use these annotations:

| Annotation | Meaning |
|------------|---------|
| `🎓 LEARNING:` | Explains a key concept |
| `🔍 INTERNAL:` | How iOS handles this internally |
| `💡 PATTERN:` | Best practice being demonstrated |
| `⚠️ IMPORTANT:` | Critical understanding point |

---

## 🎓 Prerequisites

To understand this project, you should know:

- ✅ Basic Swift syntax
- ✅ UIKit fundamentals (UIView, UIViewController)
- ✅ Basic iOS app structure (AppDelegate, UIWindow)
- ✅ Closures and optionals
- ✅ Grand Central Dispatch (GCD) basics

**Don't know these?** Start with:
1. Apple's Swift tutorials
2. Basic UIKit app tutorial
3. Then come back to this project

---

## 📚 Additional Resources

### Apple Documentation
- [UIScene](https://developer.apple.com/documentation/uikit/uiscene)
- [UISceneSession](https://developer.apple.com/documentation/uikit/uiscenesession)
- [UIWindowSceneDelegate](https://developer.apple.com/documentation/uikit/uiwindowscenedelegate)
- [Adopting Multiple Scenes](https://developer.apple.com/documentation/uikit/app_and_environment/scenes/)

### WWDC Videos
- WWDC 2019: "Multiple Windows on iPadOS"
- WWDC 2020: "Scenes: The Future of iOS Apps"

### Related Topics
- State Restoration
- Scene Restoration
- iPad Multitasking
- UIWindow and UIWindowScene

---

## ✅ Checklist: Before You Start

- [ ] Xcode installed (version 12+)
- [ ] iPhone simulator available
- [ ] iPad simulator available (optional but recommended)
- [ ] Read README.md
- [ ] Created new Xcode project (or opened existing one)
- [ ] All source files copied to project
- [ ] Info.plist configured correctly
- [ ] Project builds without errors
- [ ] App runs on iPhone simulator
- [ ] Console shows lifecycle logs

---

## 🚦 Ready to Start?

1. Open `README.md` first
2. Read through the concepts
3. Start studying the code files
4. Complete the exercises
5. **You'll master UIScene architecture!**

---

**Questions or issues?** Check the troubleshooting section or review the architecture guide.

**Happy Learning! 🎓**

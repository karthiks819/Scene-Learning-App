import Foundation

// 🎓 LEARNING: SharedDataManager handles data that needs to persist across scenes
// 
// Why is this needed?
// - Each SceneDelegate is a SEPARATE instance
// - Scenes don't share memory directly
// - Need a common storage mechanism for cross-scene state
//
// 💡 PATTERN: Use UserDefaults for simple data, files/CoreData for complex data
// ⚠️ IMPORTANT: Thread-safe! Multiple scenes can access this simultaneously

final class SharedDataManager {
    
    static let shared = SharedDataManager()
    
    private let defaults = UserDefaults.standard
    private let queue = DispatchQueue(label: "com.scenelearning.shareddata", attributes: .concurrent)
    
    // MARK: - Keys
    
    private enum Keys {
        static let globalVisitCount = "globalVisitCount"
        static let lastSceneContext = "lastSceneContext"
        static let sceneCreationTimes = "sceneCreationTimes"
        static let appTheme = "appTheme"
        static let userName = "userName"
    }
    
    private init() {
        print("💾 [SharedDataManager] Initialized")
    }
    
    // MARK: - Global Counters
    
    // 🎓 LEARNING: Track how many times ANY scene has become active
    var globalVisitCount: Int {
        get {
            return queue.sync {
                return defaults.integer(forKey: Keys.globalVisitCount)
            }
        }
        set {
            queue.async(flags: .barrier) {
                self.defaults.set(newValue, forKey: Keys.globalVisitCount)
                self.defaults.synchronize()
            }
        }
    }
    
    func incrementVisitCount() {
        globalVisitCount += 1
        print("💾 [SharedDataManager] Visit count: \(globalVisitCount)")
    }
    
    // MARK: - Scene Context Tracking
    
    // 💡 PATTERN: Track which scene context was used last
    var lastSceneContext: SceneContext? {
        get {
            return queue.sync {
                guard let rawValue = defaults.object(forKey: Keys.lastSceneContext) as? Int else {
                    return nil
                }
                return SceneContext(rawValue: rawValue)
            }
        }
        set {
            queue.async(flags: .barrier) {
                self.defaults.set(newValue?.rawValue, forKey: Keys.lastSceneContext)
            }
        }
    }
    
    // MARK: - App-Wide Settings
    
    // 🎓 LEARNING: These settings apply to ALL scenes
    var appTheme: String {
        get {
            return queue.sync {
                return defaults.string(forKey: Keys.appTheme) ?? "System Default"
            }
        }
        set {
            queue.async(flags: .barrier) {
                self.defaults.set(newValue, forKey: Keys.appTheme)
            }
        }
    }
    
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
    
    // MARK: - Scene History
    
    // 💡 PATTERN: Track when scenes were created (for debugging/learning)
    func recordSceneCreation(context: SceneContext) {
        queue.async(flags: .barrier) {
            var times = self.defaults.dictionary(forKey: Keys.sceneCreationTimes) as? [String: String] ?? [:]
            let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .medium, timeStyle: .short)
            times["\(context.name)-\(UUID().uuidString.prefix(4))"] = timestamp
            self.defaults.set(times, forKey: Keys.sceneCreationTimes)
        }
    }
    
    var sceneCreationHistory: [String: String] {
        return queue.sync {
            return defaults.dictionary(forKey: Keys.sceneCreationTimes) as? [String: String] ?? [:]
        }
    }
    
    // MARK: - Cross-Scene Communication
    
    // 🎓 LEARNING: Post notifications that all scenes can observe
    func broadcastSceneUpdate(type: String, info: [String: Any] = [:]) {
        let userInfo: [String: Any] = [
            "updateType": type,
            "info": info,
            "timestamp": Date()
        ]
        
        NotificationCenter.default.post(
            name: .sceneUpdateNotification,
            object: nil,
            userInfo: userInfo
        )
        
        print("💾 [SharedDataManager] Broadcast update: \(type)")
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let sceneUpdateNotification = Notification.Name("sceneUpdateNotification")
}

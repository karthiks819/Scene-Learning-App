import UIKit

// 🎓 LEARNING: HomeViewController is the PRIMARY scene's main view controller
// This is what users see when they first open the app
//
// 💡 PATTERN: Demonstrates how to:
//   - Access the current scene from a view controller
//   - Show scene-specific information
//   - Trigger new scene creation

class HomeViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let welcomeLabel: UILabel = {
        let label = UILabel()
        label.text = "🏠 Home Screen"
        label.font = .preferredFont(forTextStyle: .largeTitle)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    private let sceneInfoLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .body)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let visitCountLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .title3)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    // 💡 PATTERN: Action buttons for scene operations
    private let showDetailsButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Show Details", for: .normal)
        button.titleLabel?.font = .preferredFont(forTextStyle: .title3)
        return button
    }()
    
    private let openSettingsButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Open Settings", for: .normal)
        button.titleLabel?.font = .preferredFont(forTextStyle: .title3)
        return button
    }()
    
    private let newWindowButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("New Window (iPad)", for: .normal)
        button.titleLabel?.font = .preferredFont(forTextStyle: .title3)
        return button
    }()
    
    private let compactWindowButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("New Compact Window", for: .normal)
        button.titleLabel?.font = .preferredFont(forTextStyle: .title3)
        return button
    }()
    
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 20
        stack.alignment = .center
        stack.distribution = .fill
        return stack
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print("📱 [HomeVC:\(sceneIdentifier())] viewDidLoad")
        
        setupUI()
        updateSceneInfo()
        updateVisitCount()
        setupActions()
        
        // 💡 PATTERN: Record this scene creation
        SharedDataManager.shared.recordSceneCreation(context: .primary)
        SharedDataManager.shared.incrementVisitCount()
        
        // 🎓 LEARNING: Observe cross-scene notifications
        setupNotificationObserver()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Scene Learning App"
        
        // Add all views to stack
        stackView.addArrangedSubview(welcomeLabel)
        stackView.addArrangedSubview(sceneInfoLabel)
        stackView.addArrangedSubview(visitCountLabel)
        stackView.setCustomSpacing(40, after: visitCountLabel)
        stackView.addArrangedSubview(showDetailsButton)
        stackView.addArrangedSubview(openSettingsButton)
        stackView.setCustomSpacing(40, after: openSettingsButton)
        stackView.addArrangedSubview(newWindowButton)
        stackView.addArrangedSubview(compactWindowButton)
        
        view.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30)
        ])
    }
    
    private func setupActions() {
        showDetailsButton.addTarget(self, action: #selector(showDetailsTapped), for: .touchUpInside)
        openSettingsButton.addTarget(self, action: #selector(openSettingsTapped), for: .touchUpInside)
        newWindowButton.addTarget(self, action: #selector(newWindowTapped), for: .touchUpInside)
        compactWindowButton.addTarget(self, action: #selector(compactWindowTapped), for: .touchUpInside)
    }
    
    // MARK: - Scene Info
    
    // 🎓 LEARNING: Get the scene identifier for logging/debugging
    private func sceneIdentifier() -> String {
        guard let identifier = view.window?.windowScene?.session.persistentIdentifier else {
            return "unknown"
        }
        return String(identifier.prefix(8))
    }
    
    // 💡 PATTERN: Update UI with current scene information
    private func updateSceneInfo() {
        let identifier = sceneIdentifier()
        let sceneContext = SceneContext.primary // In real app, pass this through
        
        sceneInfoLabel.text = """
        🪟 Scene ID: \(identifier)
        📋 Context: \(sceneContext.name)
        📊 Active Scenes: \(SceneManager.shared.activeSceneCount)
        """
    }
    
    private func updateVisitCount() {
        visitCountLabel.text = "🔢 Total Visits: \(SharedDataManager.shared.globalVisitCount)"
    }
    
    // MARK: - Actions
    
    @objc private func showDetailsTapped() {
        print("📱 [HomeVC] Navigating to Details")
        let detailsVC = DetailViewController()
        navigationController?.pushViewController(detailsVC, animated: true)
    }
    
    @objc private func openSettingsTapped() {
        print("📱 [HomeVC] Opening Settings")
        let settingsVC = SettingsViewController()
        navigationController?.pushViewController(settingsVC, animated: true)
    }
    
    // 🎓 LEARNING: Request new scene activation (works best on iPad)
    @objc private func newWindowTapped() {
        print("📱 [HomeVC] Requesting new primary window")
        SceneManager.shared.requestNewScene(with: .primary)
        
        // 💡 PATTERN: Show alert on iPhone (where multi-scene isn't supported)
        showAlertIfSingleScene()
    }
    
    @objc private func compactWindowTapped() {
        print("📱 [HomeVC] Requesting compact window")
        SceneManager.shared.requestNewScene(with: .compact)
        showAlertIfSingleScene()
    }
    
    private func showAlertIfSingleScene() {
        // 🎓 LEARNING: On iPhone, only one scene is allowed
        // On iPad, this would actually create a new window
        if SceneManager.shared.activeSceneCount <= 1 {
            let alert = UIAlertController(
                title: "Scene Info",
                message: "On iPhone, only one scene is supported.\nTry this on iPad to see multiple scenes!",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "Got it", style: .default))
            present(alert, animated: true)
        }
    }
    
    // MARK: - Notifications
    
    private func setupNotificationObserver() {
        NotificationCenter.default.addObserver(
            forName: .sceneUpdateNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            print("📱 [HomeVC] Received scene update notification")
            self?.updateVisitCount()
        }
    }
}

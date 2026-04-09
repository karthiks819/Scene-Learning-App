import UIKit

// 🎓 LEARNING: SettingsViewController demonstrates a dedicated settings scene
// On iPad, this could be opened as a separate window alongside the main app
//
// 💡 PATTERN: Shows how scenes can have completely different root VCs

class SettingsViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "⚙️ Settings"
        label.font = .preferredFont(forTextStyle: .title1)
        label.textAlignment = .center
        return label
    }()
    
    private let userNameField: UITextField = {
        let field = UITextField()
        field.placeholder = "Enter your name"
        field.borderStyle = .roundedRect
        field.font = .preferredFont(forTextStyle: .body)
        field.textAlignment = .center
        return field
    }()
    
    private let themeLabel: UILabel = {
        let label = UILabel()
        label.text = "App Theme"
        label.font = .preferredFont(forTextStyle: .headline)
        return label
    }()
    
    private let themeSegmentedControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["System", "Light", "Dark"])
        control.selectedSegmentIndex = 0
        return control
    }()
    
    private let infoCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBlue.withAlphaComponent(0.1)
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemBlue.withAlphaComponent(0.3).cgColor
        return view
    }()
    
    private let infoLabel: UILabel = {
        let label = UILabel()
        label.text = "ℹ️ Settings are shared across all scenes. Changes here affect every window."
        label.font = .preferredFont(forTextStyle: .caption1)
        label.textColor = .systemBlue
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()
    
    private let activeScenesLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .body)
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()
    
    private let saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("💾 Save Settings", for: .normal)
        button.titleLabel?.font = .preferredFont(forTextStyle: .title3)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        return button
    }()
    
    private let mainStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 24
        stack.alignment = .fill
        return stack
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print("📱 [SettingsVC] viewDidLoad")
        
        setupUI()
        loadCurrentSettings()
        updateActiveScenesInfo()
        setupActions()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // 💡 PATTERN: Save settings when leaving
        saveSettings()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Settings"
        
        // Setup info card
        infoCardView.addSubview(infoLabel)
        infoLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            infoLabel.topAnchor.constraint(equalTo: infoCardView.topAnchor, constant: 16),
            infoLabel.leadingAnchor.constraint(equalTo: infoCardView.leadingAnchor, constant: 16),
            infoLabel.trailingAnchor.constraint(equalTo: infoCardView.trailingAnchor, constant: -16),
            infoLabel.bottomAnchor.constraint(equalTo: infoCardView.bottomAnchor, constant: -16)
        ])
        
        mainStackView.addArrangedSubview(titleLabel)
        mainStackView.addArrangedSubview(userNameField)
        mainStackView.addArrangedSubview(themeLabel)
        mainStackView.addArrangedSubview(themeSegmentedControl)
        mainStackView.addArrangedSubview(infoCardView)
        mainStackView.addArrangedSubview(activeScenesLabel)
        mainStackView.addArrangedSubview(saveButton)
        
        view.addSubview(mainStackView)
        mainStackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            mainStackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            mainStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            mainStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            mainStackView.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            infoCardView.heightAnchor.constraint(greaterThanOrEqualToConstant: 60)
        ])
    }
    
    private func loadCurrentSettings() {
        userNameField.text = SharedDataManager.shared.userName
        
        let theme = SharedDataManager.shared.appTheme
        switch theme {
        case "Light":
            themeSegmentedControl.selectedSegmentIndex = 1
        case "Dark":
            themeSegmentedControl.selectedSegmentIndex = 2
        default:
            themeSegmentedControl.selectedSegmentIndex = 0
        }
    }
    
    private func updateActiveScenesInfo() {
        let count = SceneManager.shared.activeSceneCount
        let sceneInfo = SceneManager.shared.getActiveSceneInfo()
        
        var text = "📊 Active Scenes: \(count)\n\n"
        sceneInfo.forEach { info in
            text += "• \(info.identifier.prefix(8)) - \(info.context.name)\n"
        }
        
        activeScenesLabel.text = text
    }
    
    private func setupActions() {
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        themeSegmentedControl.addTarget(self, action: #selector(themeChanged), for: .valueChanged)
    }
    
    // MARK: - Actions
    
    @objc private func saveTapped() {
        saveSettings()
        
        // 💡 PATTERN: Broadcast update to all scenes
        SharedDataManager.shared.broadcastSceneUpdate(
            type: "settingsChanged",
            info: ["user": SharedDataManager.shared.userName]
        )
        
        let alert = UIAlertController(title: "Saved", message: "Settings saved for all scenes", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    @objc private func themeChanged() {
        // Apply theme immediately
        switch themeSegmentedControl.selectedSegmentIndex {
        case 1:
            SharedDataManager.shared.appTheme = "Light"
            overrideUserInterfaceStyle = .light
        case 2:
            SharedDataManager.shared.appTheme = "Dark"
            overrideUserInterfaceStyle = .dark
        default:
            SharedDataManager.shared.appTheme = "System Default"
            overrideUserInterfaceStyle = .unspecified
        }
    }
    
    private func saveSettings() {
        if let name = userNameField.text, !name.isEmpty {
            SharedDataManager.shared.userName = name
        }
    }
}

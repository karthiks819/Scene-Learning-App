import UIKit

// 🎓 LEARNING: DetailViewController demonstrates a SECONDARY scene's content
// This would typically be shown in a split-view or detail window on iPad
//
// 💡 PATTERN: Shows how different scenes can have different content/behavior

class DetailViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "📖 Detail View"
        label.font = .preferredFont(forTextStyle: .title1)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    private let infoTextView: UITextView = {
        let textView = UITextView()
        textView.font = .preferredFont(forTextStyle: .body)
        textView.textAlignment = .natural
        textView.isEditable = false
        textView.isScrollEnabled = true
        textView.textColor = .label
        textView.backgroundColor = .secondarySystemBackground
        textView.layer.cornerRadius = 12
        textView.textContainerInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        return textView
    }()
    
    private let sceneDiagramView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray5
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let diagramLabel: UILabel = {
        let label = UILabel()
        label.text = "Scene Architecture Diagram"
        label.font = .preferredFont(forTextStyle: .caption1)//.preferredFont(forTextStyle: .caption1, weight: .bold)
        label.textAlignment = .center
        return label
    }()
    
    private let backButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("← Back to Home", for: .normal)
        button.titleLabel?.font = .preferredFont(forTextStyle: .title3)
        return button
    }()
    
    private let mainStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 20
        stack.alignment = .fill
        return stack
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print("📱 [DetailVC] viewDidLoad")
        
        setupUI()
        setupDiagram()
        updateInfoText()
        setupActions()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Detail"
        
        mainStackView.addArrangedSubview(titleLabel)
        mainStackView.addArrangedSubview(infoTextView)
        mainStackView.addArrangedSubview(diagramLabel)
        mainStackView.addArrangedSubview(sceneDiagramView)
        mainStackView.addArrangedSubview(backButton)
        
        view.addSubview(mainStackView)
        mainStackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            mainStackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            mainStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            mainStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            mainStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            sceneDiagramView.heightAnchor.constraint(equalToConstant: 180)
        ])
    }
    
    // 🎓 LEARNING: Create a visual diagram showing scene architecture
    private func setupDiagram() {
        // Clear existing subviews
        sceneDiagramView.subviews.forEach { $0.removeFromSuperview() }
        
        // Create diagram labels showing the architecture
        let items = [
            "🏛 AppDelegate",
            "     ↓",
            "🎬 SceneManager",
            "     ↓",
            "┌─────────────────┐",
            "│ 🪟 Scene 1     │",
            "│  - Window       │",
            "│  - Root VC      │",
            "└─────────────────┘",
            "         ↕ (on iPad)",
            "┌─────────────────┐",
            "│ 🪟 Scene 2     │",
            "│  - Window       │",
            "│  - Root VC      │",
            "└─────────────────┘"
        ]
        
        let diagramStack = UIStackView()
        diagramStack.axis = .vertical
        diagramStack.spacing = 2
        diagramStack.alignment = .center
        
        items.forEach { text in
            let label = UILabel()
            label.text = text
            label.font = .monospacedSystemFont(ofSize: 11, weight: .regular)
            label.textAlignment = .center
            diagramStack.addArrangedSubview(label)
        }
        
        sceneDiagramView.addSubview(diagramStack)
        diagramStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            diagramStack.centerXAnchor.constraint(equalTo: sceneDiagramView.centerXAnchor),
            diagramStack.centerYAnchor.constraint(equalTo: sceneDiagramView.centerYAnchor)
        ])
    }
    
    private func updateInfoText() {
        let infoText = """
        🎓 About This View:
        
        The DetailViewController demonstrates how different 
        view controllers can be used in different scenes.
        
        Key Concepts:
        • Each scene has its own navigation stack
        • Scenes share the same AppDelegate
        • Data persists across scenes via SharedDataManager
        
        Current Scene Count: \(SceneManager.shared.activeSceneCount)
        Global Visits: \(SharedDataManager.shared.globalVisitCount)
        
        Try opening multiple scenes on iPad to see how 
        each scene maintains its own independent state!
        """
        
        infoTextView.text = infoText
    }
    
    private func setupActions() {
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
    }
    
    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }
}

import UIKit

// Shared loading and error behaviour for all network screens.
class Screen: UIViewController {
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!

    private(set) var busy = false

    override func viewDidLoad() {
        super.viewDidLoad()
        message("")
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 250/255, green: 249/255, blue: 246/255, alpha: 1)
        appearance.shadowColor = .clear
        appearance.titleTextAttributes = [.foregroundColor: UIColor(red: 33/255, green: 107/255, blue: 70/255, alpha: 1)]
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationItem.backButtonDisplayMode = .minimal
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let root = self is LoginViewController || self is HomeViewController || self is StaffViewController || self is AdminViewController
        navigationController?.setNavigationBarHidden(root, animated: animated)
    }

    func message(_ text: String) {
        statusLabel.text = text
        statusLabel.isHidden = text.isEmpty
    }

    func load(_ work: @escaping () async throws -> Void) {
        guard !busy else { return }
        busy = true
        spinner.startAnimating()
        message("Loading…")
        Task { @MainActor in
            defer { spinner.stopAnimating(); busy = false }
            do {
                try await work()
                if statusLabel.text == "Loading…" { message("") }
            } catch {
                message(error.localizedDescription)
            }
        }
    }

    func screen<T: UIViewController>(_ id: String) -> T? {
        storyboard?.instantiateViewController(withIdentifier: id) as? T
    }

    func push(_ id: String) {
        if let next: UIViewController = screen(id) { navigationController?.pushViewController(next, animated: true) }
    }

    func confirm(_ title: String, action: @escaping () -> Void) {
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Continue", style: .default) { _ in action() })
        present(alert, animated: true)
    }

    func logout() {
        APIService.shared.logout()
        navigationController?.popToRootViewController(animated: true)
    }
}

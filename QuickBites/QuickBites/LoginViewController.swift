import UIKit

final class LoginViewController: Screen {
    @IBOutlet private weak var nameField: UITextField!
    @IBOutlet private weak var emailField: UITextField!
    @IBOutlet private weak var passwordField: UITextField!
    @IBOutlet private weak var headingLabel: UILabel!
    @IBOutlet private weak var submitButton: UIButton!
    @IBOutlet private weak var modeButton: UIButton!

    private var registering = false

    override func viewDidLoad() {
        super.viewDidLoad()
        nameField.isHidden = true
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        passwordField.text = ""
        message("")
    }

    // MARK: - Actions
    @IBAction private func changeMode(_ sender: UIButton) {
        guard !busy else { return }
        registering.toggle()
        nameField.isHidden = !registering
        headingLabel.text = registering ? "Create an account" : "Welcome back"
        submitButton.setTitle(registering ? "Sign Up" : "Sign In", for: .normal)
        modeButton.setTitle(registering ? "Already registered? Sign in" : "New student? Create an account", for: .normal)
    }

    @IBAction private func demo(_ sender: UIButton) {
        guard !busy else { return }
        APIService.shared.enterDemo()
        push("Home")
    }

    @IBAction private func submit(_ sender: UIButton) {
        let email = (emailField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordField.text ?? ""
        let name = (nameField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard email.lowercased().hasSuffix("@kbtu.kz"), !password.isEmpty else {
            message("Enter your university email and password.")
            return
        }
        guard !registering || !name.isEmpty else { message("Enter your name."); return }
        view.endEditing(true)
        let isRegistering = registering
        load {
            if isRegistering {
                try await APIService.shared.register(name: name, email: email, password: password)
            } else {
                try await APIService.shared.login(email: email, password: password)
            }
            self.navigationController?.setNavigationBarHidden(false, animated: true)
            switch APIService.shared.user?.role {
            case "CAMPUS_ADMIN": self.push("Admin")
            case "BUFFET_STAFF": self.push("Staff")
            default: self.push("Home")
            }
        }
    }
}

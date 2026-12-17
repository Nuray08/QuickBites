import UIKit

final class AdminViewController: Screen {
    @IBOutlet private weak var countLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        refresh()
    }

    private func refresh() {
        load {
            let buffets = try await APIService.shared.buffets()
            self.countLabel.text = "\(buffets.count) campus buffets"
        }
    }

    // A simple reusable form. The alert returns entered text via a closure.
    private func form(_ title: String, fields: [String], secure: Bool = false,
                      completion: @escaping ([String]) -> Void) {
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        for (index, name) in fields.enumerated() {
            alert.addTextField { field in
                field.placeholder = name
                field.isSecureTextEntry = secure && index == fields.count - 1
                field.autocapitalizationType = .none
            }
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak alert] _ in
            let values = alert?.textFields?.map { $0.text ?? "" } ?? []
            guard values.count == fields.count, values.allSatisfy({ !$0.isEmpty }) else {
                self.message("Fill all fields.")
                return
            }
            completion(values)
        })
        present(alert, animated: true)
    }

    @IBAction private func addStaff(_ sender: UIButton) {
        form("Create staff account", fields: ["Name", "University email", "Temporary password"], secure: true) { values in
            self.load {
                let staff = try await APIService.shared.createStaff(name: values[0], email: values[1], password: values[2])
                self.message("Staff created. Owner ID: " + staff.id.uuidString)
            }
        }
    }

    @IBAction private func addBuffet(_ sender: UIButton) {
        form("Create buffet", fields: ["Name", "Location", "Owner UUID"]) { values in
            guard let id = UUID(uuidString: values[2]) else { self.message("Invalid owner ID."); return }
            self.load {
                let buffet = try await APIService.shared.createBuffet(name: values[0], location: values[1], owner: id)
                self.message("Created " + buffet.name)
                let buffets = try await APIService.shared.buffets()
                self.countLabel.text = "\(buffets.count) campus buffets"
            }
        }
    }

    @IBAction private func manageUser(_ sender: UIButton) {
        form("Update user status", fields: ["User UUID", "Active: yes or no"]) { values in
            guard let id = UUID(uuidString: values[0]), ["yes", "no"].contains(values[1].lowercased()) else {
                self.message("Enter a valid UUID and yes or no."); return
            }
            self.load {
                let user = try await APIService.shared.changeActive(id, active: values[1].lowercased() == "yes")
                self.message(user.username + (user.active ? " is active." : " is inactive."))
            }
        }
    }

    @IBAction private func profile(_ sender: UIButton) { push("Profile") }
}


import SwiftUI

struct AuthTestView: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var result = ""
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 20) {
            Text(settings.text("QuickBites API Test"))
                .font(.title)
                .bold()

            TextField(settings.text("Username"), text: $username)
                .textFieldStyle(.roundedBorder)

            TextField(settings.text("Email"), text: $email)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .textFieldStyle(.roundedBorder)

            SecureField(settings.text("Password"), text: $password)
                .textFieldStyle(.roundedBorder)

            Button(settings.text("Register")) {
                Task {
                    await register()
                }
            }
            .disabled(isLoading)

            Button(settings.text("Login")) {
                Task {
                    await login()
                }
            }
            .disabled(isLoading)

            Text(settings.text(result))
                .font(.footnote)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    @MainActor
    private func register() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.register(
                username: username,
                email: email,
                password: password
            )

            result = settings.format("Registered: %@", response.user.username)
        } catch {
            result = error.localizedDescription
        }
    }

    @MainActor
    private func login() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.login(
                email: email,
                password: password
            )

            result = settings.format("Logged in: %@", response.user.username)
        } catch {
            result = error.localizedDescription
        }
    }
}

#Preview {
    AuthTestView().environmentObject(AppSettings())
}

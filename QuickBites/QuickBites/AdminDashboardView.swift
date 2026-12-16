//
//  AdminDashboardView.swift
//  QuickBites
//
//  Created by Karakat Tursynbayeva on 11/5/26.
//

import SwiftUI

struct AdminDashboardView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var session: SessionManager
    @State private var staffName = ""
    @State private var staffEmail = ""
    @State private var staffPassword = ""
    @State private var buffetName = ""
    @State private var buffetLocation = ""
    @State private var buffetOwner = ""
    @State private var userId = ""
    @State private var active = true
    @State private var buffets: [Buffet] = []
    @State private var message: (key: String, args: [String])?
    @State private var error: String?
    @State private var busy = false
    var body: some View {
        NavigationStack {
            Form {
                Section(settings.text("Administrator")) {
                    Text(session.user?.email ?? "")
                    LanguagePicker()
                    Button(settings.text("Sign Out")) { session.signOut() }
                }
                Section(settings.text("Create Staff Account")) {
                    TextField(settings.text("Full name"), text: $staffName)
                    TextField(settings.text("University email"), text: $staffEmail).textInputAutocapitalization(.never)
                    SecureField(settings.text("Temporary password (10+ characters)"), text: $staffPassword)
                    Button(settings.text("Create Staff")) { Task { await createStaff() } }.disabled(busy)
                }
                Section(settings.text("Create Buffet")) {
                    TextField(settings.text("Buffet name"), text: $buffetName)
                    TextField(settings.text("Location"), text: $buffetLocation)
                    TextField(settings.text("Staff owner UUID"), text: $buffetOwner).textInputAutocapitalization(.never)
                    Button(settings.text("Create Buffet")) { Task { await createBuffet() } }.disabled(busy)
                }
                Section(settings.text("Update User Status")) {
                    TextField(settings.text("User UUID"), text: $userId).textInputAutocapitalization(.never)
                    Toggle(settings.text("Account Active"), isOn: $active)
                    Button(settings.text("Update User")) { Task { await updateUser() } }.disabled(busy)
                }
                Section(settings.text("All Buffets")) {
                    ForEach(buffets) { buffet in
                        NavigationLink(destination: StaffBuffetView(buffet: buffet)) {
                            VStack(alignment: .leading) {
                                Text(buffet.name)
                                Text(buffet.location).font(.caption).foregroundStyle(.gray)
                                Text(settings.format("Owner: %@", buffet.ownerId.uuidString)).font(.caption2).textSelection(.enabled)
                            }
                        }
                    }
                }
                if let message { Section { Text(settings.formatArguments(message.key, message.key == "%@ is now %@." ? [message.args[0], settings.text(message.args[1])] : message.args)).foregroundStyle(.green) } }
                if let error { Section { Text(settings.text(error)).foregroundStyle(.red) } }
            }
            .navigationTitle(settings.text("Admin Dashboard"))
            .refreshable { await load() }
            .task { await load() }
        }
    }
    @MainActor private func load() async {
        do { buffets = try await APIService.shared.getBuffets() }
        catch { self.error = error.localizedDescription }
    }
    @MainActor private func createStaff() async {
        busy = true; error = nil; message = nil
        defer { busy = false }
        do {
            let staff = try await APIService.shared.createStaff(username: staffName, email: staffEmail, password: staffPassword)
            message = ("Staff created. Owner UUID: %@", [staff.id.uuidString])
            buffetOwner = staff.id.uuidString
            staffPassword = ""
        } catch { self.error = error.localizedDescription }
    }
    @MainActor private func createBuffet() async {
        guard let owner = UUID(uuidString: buffetOwner) else { error = "Enter a valid staff owner UUID."; return }
        busy = true; error = nil; message = nil
        defer { busy = false }
        do {
            let buffet = try await APIService.shared.createBuffet(name: buffetName, location: buffetLocation, ownerId: owner)
            message = ("Buffet created: %@", [buffet.name])
            await load()
        } catch { self.error = error.localizedDescription }
    }
    @MainActor private func updateUser() async {
        guard let id = UUID(uuidString: userId) else { error = "Enter a valid user UUID."; return }
        busy = true; error = nil; message = nil
        defer { busy = false }
        do {
            let user = try await APIService.shared.setUserActive(id, active: active)
            message = ("%@ is now %@.", [user.username, user.active ? "active" : "inactive"])
        } catch { self.error = error.localizedDescription }
    }
}

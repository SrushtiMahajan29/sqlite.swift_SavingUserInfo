//
//  ContentView.swift
//  sqliteDemo
//
//  Created by Srushti Mahajan on 01/09/25.
/*import SwiftUI

struct ContentView: View {
    @State private var name = ""
    @State private var mail = ""
    @State private var ageText = ""
    @State private var users: [User] = []

    var body: some View {
        NavigationView {
            VStack(spacing: 12) {
                TextField("Username", text: $name)
                    .textFieldStyle(.roundedBorder)
                TextField("Email", text: $mail)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                TextField("Age", text: $ageText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    
                HStack{
                    Button("Save") {
                      
                        do {
                            try Database.shared.delete(id: <#T##Int64#>)
                            try reload()
                            name = ""; mail = ""; ageText = ""
                        } catch {
                            print("Insert error:", error)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("Delete") {
                        guard
                            !name.trimmingCharacters(in: .whitespaces).isEmpty,
                            !mail.trimmingCharacters(in: .whitespaces).isEmpty,
                            let age = Int(ageText)
                        else { return }

                        do {
                            try Database.shared.insert(username: name, email: mail, age: age)
                            try reload()
                            name = ""; mail = ""; ageText = ""
                        } catch {
                            print("Insert error:", error)
                        }
                    }
                    .buttonStyle(.borderedProminent)                }
                List(users) { u in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(u.username).font(.headline)
                        Text(u.email).font(.subheadline)
                        Text("Age: \(u.age)").font(.caption)
                    }
                }
                .listStyle(.plain)
            }
            .padding()
            .navigationTitle("SQLite Demo")
            .onAppear {
                do { try reload() } catch { print("Fetch error:", error) }
            }
        }
    }

    private func reload() throws {
        users = try Database.shared.fetchAll()
    }
}
*/

import SwiftUI

struct ContentView: View {
    @State private var name = ""
    @State private var mail = ""
    @State private var ageText = ""
    @State private var users: [User] = []

    var body: some View {
        NavigationView {
            VStack(spacing: 12) {
                TextField("Username", text: $name)
                    .textFieldStyle(.roundedBorder)
                TextField("Email", text: $mail)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                TextField("Age", text: $ageText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)

                Button("Save") {
                    guard
                        !name.trimmingCharacters(in: .whitespaces).isEmpty,
                        !mail.trimmingCharacters(in: .whitespaces).isEmpty,
                        let age = Int(ageText)
                    else { return }

                    do {
                        try Database.shared.insert(username: name, email: mail, age: age)
                        try reload()
                        name = ""; mail = ""; ageText = ""
                    } catch {
                        print("Insert error:", error)
                    }
                }
                .buttonStyle(.borderedProminent)

                List {
                    ForEach(users) { u in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(u.username).font(.headline)
                                Text(u.email).font(.subheadline)
                                Text("Age: \(u.age)").font(.caption)
                            }
                            Spacer()
                            Button("Edit") {
                                updateEmailPrompt(for: u)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .onDelete(perform: deleteUser)
                }
            }
            .padding()
            .navigationTitle("SQLite Demo")
            .onAppear {
                do { try reload() } catch { print("Fetch error:", error) }
            }
        }
    }

    private func reload() throws {
        users = try Database.shared.fetchAll()
    }

    private func deleteUser(at offsets: IndexSet) {
        for index in offsets {
            let user = users[index]
            do {
                try Database.shared.delete(id: user.id)
            } catch {
                print("Delete failed:", error)
            }
        }
        do { try reload() } catch { print("Reload failed:", error) }
    }

    private func updateEmailPrompt(for user: User) {
        // Simple alert-style prompt using UIAlertController
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = scene.windows.first?.rootViewController else { return }

        let alert = UIAlertController(title: "Update Email", message: "Enter new email for \(user.username)", preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "New Email"
            textField.text = user.email
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Update", style: .default, handler: { _ in
            if let newEmail = alert.textFields?.first?.text, !newEmail.isEmpty {
                do {
                    try Database.shared.updateEmail(id: user.id, to: newEmail)
                    try reload()
                } catch {
                    print("Update failed:", error)
                }
            }
        }))
        rootVC.present(alert, animated: true)
    }
}

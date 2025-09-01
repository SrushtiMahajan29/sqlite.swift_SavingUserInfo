//
//  Database.swift
//  sqliteDemo
//
//  Created by Srushti Mahajan on 01/09/25.
//


import Foundation
import SQLite // the wrapper we added via SPM

final class Database {
    static let shared = Database()
    let db: Connection

    // Table + columns (use the SQLite.Expression prefix!)
    let users = Table("users")
    let id = SQLite.Expression<Int64>("id")
    let username = SQLite.Expression<String>("username")
    let email = SQLite.Expression<String>("email")
    let age = SQLite.Expression<Int>("age")

    private init() {
        do {
            // DB file in Documents/
            let docs = try FileManager.default.url(
                for: .documentDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            let url = docs.appendingPathComponent("Demo.sqlite3")
            db = try Connection(url.path)

            // (Optional) log generated SQL to the console
            db.trace { print("SQL:", $0) }

            // Create table once
            try db.run(users.create(ifNotExists: true) { t in
                t.column(id, primaryKey: true) // INTEGER PRIMARY KEY NOT NULL
                t.column(username)
                t.column(email, unique: true)
                t.column(age)
            })

            print("DB at:", url.path)
        } catch {
            fatalError("Database init failed: \(error)")
        }
    }

    func insert(username name: String, email mail: String, age years: Int) throws {
        let insert = users.insert(
            self.username <- name,
            self.email <- mail,
            self.age <- years
        )
        try db.run(insert)
    }

    func fetchAll() throws -> [User] {
        var result: [User] = []
        for row in try db.prepare(users.order(id.desc)) {
            result.append(
                User(
                    id: row[id],
                    username: row[username],
                    email: row[email],
                    age: row[age]
                )
            )
        }
        return result
    }
    
    func delete(id userID: Int64) throws {
        let row = users.filter(id == userID)
        try db.run(row.delete())
    }
    
    func updateEmail(id userID: Int64, to newEmail: String) throws {
        let row = users.filter(id == userID)
        try db.run(row.update(email <- newEmail))
    }
}

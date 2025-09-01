//
//  User.swift
//  sqliteDemo
//
//  Created by Srushti Mahajan on 01/09/25.
//


import Foundation

struct User: Identifiable, Hashable {
    let id: Int64
    let username: String
    let email: String
    let age: Int
}

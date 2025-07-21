//
//  UserModel.swift
//  JSON Parsing Practice
//
//  Created by haroon on 21/07/2025.
//

import Foundation

struct UserModel : Codable {
    let users : [User]
}

struct User : Codable{
    let id :Int
    let name : String
    let age : Int
    let email : String
    let skills : [String]
}

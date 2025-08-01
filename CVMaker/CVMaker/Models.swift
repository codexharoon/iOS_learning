//
//  Models.swift
//  CVMaker
//
//  Created by haroon on 01/08/2025.
//

import Foundation

struct PersonalInfo : Codable {
    var fullName : String
    var email : String
    var phone : String
    var profession : String
    var profileImageData : Data?
}

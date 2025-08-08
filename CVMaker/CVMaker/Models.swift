//
//  Models.swift
//  CVMaker
//
//  Created by haroon on 01/08/2025.
//

import Foundation

// user cv personal info

struct PersonalInfo : Codable {
    var fullName : String
    var email : String
    var phone : String
    var profession : String
    var profileImageData : Data?
}


// user cv educational info

struct Education : Codable {
    var field : String
    var institute : String
    var grade : String
    var year : String
}


struct EducationalInfo : Codable {
    var educations : [Education]
}


// user cv experience info

struct Experience : Codable {
    var companyName : String
    var jobTitle : String
    var city : String
    var description : String
    var startPeriod : String
    var endPeriod : String
}

struct ExperienceInfo : Codable {
    var experiences : [Experience]
}


// user cv skills info

struct Skill : Codable {
    var skillName : String
}

struct SkillsInfo : Codable {
    var skills : [Skill]
}

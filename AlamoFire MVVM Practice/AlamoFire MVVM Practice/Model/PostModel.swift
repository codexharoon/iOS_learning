//
//  PostModel.swift
//  AlamoFire MVVM Practice
//
//  Created by haroon on 21/07/2025.
//

import Foundation
import UIKit

struct PostModel : Codable{
    let userId : Int
    let id : Int
    let title : String
    let body : String
}

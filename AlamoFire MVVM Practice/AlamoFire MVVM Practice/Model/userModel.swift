//
//  userModel.swift
//  AlamoFire MVVM Practice
//
//  Created by haroon on 19/07/2025.
//

import Foundation
import UIKit

struct UserModel : Codable{
    let userId : Int
    let id : Int
    let title : String
    let completed : Bool
    
    
    func getCompletionStatus() -> (String,UIColor) {
        if self.completed {
            return ("Completed",.green)
        }
        else{
            return ("Not Completed",.yellow)
        }
    }
    
}

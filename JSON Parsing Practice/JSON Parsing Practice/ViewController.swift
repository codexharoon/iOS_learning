//
//  ViewController.swift
//  JSON Parsing Practice
//
//  Created by haroon on 21/07/2025.
//

import UIKit

class ViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
//        readUsersDataFromJsonFile()
        jsonParsingUsingCodable()
    }
    
    
    func readUsersDataFromJsonFile(){
        if let path = Bundle.main.path(forResource: "data", ofType: "json"){
            
            do{
                let data = try Data(contentsOf: URL(fileURLWithPath: path))
                
                if let parsedData = try JSONSerialization.jsonObject(with: data, options: []) as? [String:Any] {
                        
                    if let users = parsedData["users"] as? [[String:Any]]{
                        for user in users {
                            
                            let name = user["name"] ?? "No Name"
                            let email = user["email"] ?? "No email"
                            
                            print(name)
                            print(email)
                        }
                    }
                    
                }
                
            }
            catch let error{
                print(error.localizedDescription)
            }
            
        }
    }
    
    
    
    func jsonParsingUsingCodable(){
        if let path = Bundle.main.path(forResource: "data", ofType: "json"){
            
            do {
                let data = try Data(contentsOf: URL(fileURLWithPath: path))
                
                if let parsedData = try? JSONDecoder().decode(UserModel.self,from: data) {
                    
                    let users = parsedData.users
                    
                    for user in users {
                        
                        let name = user.name
                        let email = user.email
                        
                        print(name)
                        print(email)
                    }
                    
                }
            }
            catch let error {
                print(error.localizedDescription)
            }
            
        }
    }
}


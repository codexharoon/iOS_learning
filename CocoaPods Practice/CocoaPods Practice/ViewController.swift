//
//  ViewController.swift
//  CocoaPods Practice
//
//  Created by haroon on 19/07/2025.
//

import UIKit
import Alamofire

class ViewController: UIViewController {
    
    var usersArr = [UserModel]()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        Task{
            getAllUsers()
        }
    }
    
    func getAllUsers(){
        let url = "https://jsonplaceholder.typicode.com/todos"
        
        AF.request(url).response {response in
                
            if let data = response.data {
                do{
                    let decoder = JSONDecoder()
                    decoder.keyDecodingStrategy = .convertFromSnakeCase
                    
                    let data = try decoder.decode([UserModel].self, from: data)
                    
                    self.usersArr.append(contentsOf: data)
                    
                    print(self.usersArr)
                }
                catch let error{
                    print(error.localizedDescription)
                }
            }
        }
    }
}


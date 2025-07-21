//
//  userViewModel.swift
//  AlamoFire MVVM Practice
//
//  Created by haroon on 19/07/2025.
//

import Foundation
import Alamofire

class UserViewModel{
    var usersArr = [UserModel]()
    weak var vc : ViewController?
    
    
    func getAllUsers(){
        let url = "https://jsonplaceholder.typicode.com/todos"
        
        AF.request(url).response {response in
                
            if let data = response.data {
                do{
                    let decoder = JSONDecoder()
                    decoder.keyDecodingStrategy = .convertFromSnakeCase
                    
                    let data = try decoder.decode([UserModel].self, from: data)
                    
                    self.usersArr.append(contentsOf: data)
                    
                    DispatchQueue.main.async {
                        self.vc?.userDataTable.reloadData()
                    }
                    
//                    print(self.usersArr)
                }
                catch let error{
                    print(error.localizedDescription)
                }
            }
        }
    }
    
}

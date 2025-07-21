//
//  PostViewModel.swift
//  AlamoFire MVVM Practice
//
//  Created by haroon on 21/07/2025.
//

import Foundation

class PostViewModel{
//    weak var vc : ViewController?
    
    
    // post api call practice
    
    func makePostRequest(){
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/posts") else {return}
        
        var request = URLRequest(url:url)
        
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = PostModel(userId: 1, id: 1, title: "foo", body: "bar")
        
        request.httpBody = try? JSONEncoder().encode(body)
        
        URLSession.shared.dataTask(with: request, completionHandler: {data, response,error in
            
            guard let data = data else {return}
            
            if error != nil {
                print(error!.localizedDescription)
                return
            }
            
            do{
                let res = try JSONDecoder().decode(PostModel.self, from: data)
                
                print(res)
            }
            catch let error{
                print(error.localizedDescription)
            }
        }).resume()
    }
}

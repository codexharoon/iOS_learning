//
//  SecondViewController.swift
//  API Practice
//
//  Created by haroon on 18/07/2025.
//

import UIKit

class SecondViewController: UIViewController {
    var username: String = ""
    
    @IBOutlet weak var myImage: UIImageView!
    
    @IBOutlet weak var myLabel: UILabel!
    
    @IBOutlet weak var bioText: UITextView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        Task{
            do{
                try await getGithubUserData()
            }
            catch{
                print(error)
            }
        }
    }
    

    func getGithubUserData() async throws {
        let data = try await getGithubUser(username: username)
        
        print("username: \(data.login)")
        print("bio: \(data.bio)")
        print("avatar_url: \(data.avatarUrl)")
        
        myLabel.text = data.login
        bioText.text = data.bio
        
//        try await loadImage(url: data.avatarUrl)
        
        myImage.imageFromServerURL(data.avatarUrl, placeHolder: UIImage(systemName: "person.circle"))
    }
    
    
    func loadImage(url:String) async throws{
        guard let url = URL(string: url) else {return}
            
        do{
            let data = try Data(contentsOf: url)
            
            DispatchQueue.main.async{
                self.myImage.image = UIImage(data: data)
            }
        }
        catch{
            print(error)
        }
        
    }

}

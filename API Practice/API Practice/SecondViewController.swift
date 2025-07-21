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
    
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        myImage.isHidden = true
        myLabel.isHidden = true
        bioText.isHidden = true
        
        activityIndicator.center = view.center
        activityIndicator.style = .large
        activityIndicator.hidesWhenStopped = true
        
        Task{
            do{
                try await getGithubUserData()
            }
            catch{
                print(error)
                activityIndicator.stopAnimating()
                
                showErrorAlert()
            }
        }
    }
    
    @MainActor
    func getGithubUserData() async throws {
        self.view.isUserInteractionEnabled = false
        activityIndicator.startAnimating()
        
        let data = try await getGithubUser(username: username)
        
        print("username: \(data.login)")
        print("bio: \(data.bio)")
        print("avatar_url: \(data.avatarUrl)")
        
        myLabel.text = data.login
        bioText.text = data.bio
        
//        try await loadImage(url: data.avatarUrl)
        
        myImage.imageFromServerURL(data.avatarUrl, placeHolder: UIImage(systemName: "person.circle"))
        
        activityIndicator.stopAnimating()
        self.view.isUserInteractionEnabled = true
        
        myImage.isHidden = false
        myLabel.isHidden = false
        bioText.isHidden = false
    }
    
    
    func showErrorAlert(){
        let alert = UIAlertController(title: "Something went wrong", message: "Invalid username or response from server", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: {_ in
            self.navigationController?.popViewController(animated: true)
        }))
        
        self.present(alert,animated: true)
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

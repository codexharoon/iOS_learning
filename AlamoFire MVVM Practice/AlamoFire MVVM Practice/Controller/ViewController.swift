//
//  ViewController.swift
//  AlamoFire MVVM Practice
//
//  Created by haroon on 19/07/2025.
//

import UIKit

class ViewController: UIViewController, UITableViewDataSource,UITableViewDelegate {
    
    let userViewModel = UserViewModel()
    let postViewModel = PostViewModel()

    @IBOutlet weak var userDataTable: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        userViewModel.vc = self
        userViewModel.getAllUsers()
        
        postViewModel.makePostRequest()
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return userViewModel.usersArr.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell") as! TableViewCell
        
        let userData = userViewModel.usersArr[indexPath.row]
        
        cell.idLabel.text = "\(userData.id)"
        cell.titleLabel.text = userData.title
        
        let (status,statusColor) = userData.getCompletionStatus()
        cell.completedLabel.text = "\(status)"
        cell.backgroundColor = statusColor
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        userDataTable.deselectRow(at: indexPath, animated: true)
    }


}


//
//  ViewController.swift
//  API Practice
//
//  Created by haroon on 18/07/2025.
//

import UIKit

class ViewController: UIViewController {
    
    @IBOutlet weak var usernameTxt: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
    }
    
    
    
    @IBAction func submitButtonAction(_ sender: UIButton) {
        let username = usernameTxt.text ?? ""
        if username.isEmpty{return}
        
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "SecondViewController") as! SecondViewController
        
        vc.username = username
        
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}
    


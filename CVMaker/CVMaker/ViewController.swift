//
//  ViewController.swift
//  CVMaker
//
//  Created by haroon on 31/07/2025.
//

import UIKit

class ViewController: UIViewController {

    
    @IBOutlet weak var floatingBtn: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        // floating action btn
        floatingBtn.layer.cornerRadius = floatingBtn.frame.height / 2
        floatingBtn.layer.shadowColor = UIColor.black.cgColor
        floatingBtn.layer.shadowOpacity = 0.25
        floatingBtn.layer.shadowRadius = 5
        floatingBtn.layer.shadowOffset = CGSize(width: 0, height: 10)
        
    }
    
    
    @IBAction func floatingBtnAction(_ sender: UIButton) {
        let userPersonelInfoVC = self.storyboard?.instantiateViewController(withIdentifier: "UserPersonelInfoViewController") as! UserPersonelInfoViewController
        
        self.navigationController?.pushViewController(userPersonelInfoVC, animated: true)
    }
    
}


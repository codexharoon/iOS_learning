//
//  SettingsViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 01/09/2025.
//

import UIKit

class SettingsViewController: UIViewController {
    
    @IBOutlet weak var topView: UIView!
    
    
    @IBOutlet weak var headerView: UIView!

    
    @IBOutlet weak var shareView: UIView!
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        self.makeRoundedView(views: [
            topView,
            headerView,
            shareView
        ])
        
    }
    
    
    // make view rounded
    
    func makeRoundedView(views : [UIView], radius : CGFloat = 25){
        for view in views {
            view.layer.cornerRadius = radius
            view.layer.masksToBounds = true
        }
    }
    
    
    // back btn
    
    @IBAction func backBtnAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    
    // share btn
    
    @IBAction func shareBtnAction(_ sender: Any) {
    }
    
    
    
}

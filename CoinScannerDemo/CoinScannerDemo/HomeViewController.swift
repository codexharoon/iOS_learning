//
//  HomeViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 21/08/2025.
//

import UIKit

class HomeViewController: UIViewController {
    
    
    @IBOutlet weak var headerView: UIView!
    
    @IBOutlet weak var diamondBtn: UIButton!
    
    @IBOutlet weak var settingsBtn: UIButton!
    
    
    @IBOutlet weak var identifyCoinBtn: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        
        // header view
        
        self.headerView.layer.cornerRadius = 25
        self.headerView.layer.maskedCorners = [
            .layerMinXMaxYCorner,
            .layerMaxXMaxYCorner
        ]
        self.headerView.clipsToBounds = true
        
        
        // identify coin
        
        self.identifyCoinBtn.layer.cornerRadius = 25
        self.identifyCoinBtn.layer.masksToBounds = true
    }
    


  

}

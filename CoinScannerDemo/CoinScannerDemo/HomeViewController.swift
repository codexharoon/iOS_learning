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
    
    
    @IBOutlet weak var coinScannerBtn: UIButton!
    
    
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
        
        
        // coin scanner btn
        
        self.coinScannerBtn.layer.cornerRadius = self.coinScannerBtn.frame.height / 2
        self.coinScannerBtn.layer.masksToBounds = true
    }
    
    
    
    // identify coin
    
    
    @IBAction func identifyCoinBtnAction(_ sender: Any) {
        self.goToCoinScannerVC()
    }
    
    
    @IBAction func coinScannerBtnAction(_ sender: Any) {
        self.goToCoinScannerVC()
    }
    
    
    func goToCoinScannerVC(){
        let coinScanVC = self.storyboard?.instantiateViewController(identifier: "CoinScannerViewController") as! CoinScannerViewController
        
        coinScanVC.modalPresentationStyle = .fullScreen
        
        present(coinScanVC, animated: true)
    }
    
  

}

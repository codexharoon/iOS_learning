//
//  ProViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 28/08/2025.
//

import UIKit

class ProViewController: UIViewController {
    
    
    @IBOutlet weak var closeBtn: UIButton!
    
    
    @IBOutlet weak var ContinueForFreeLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        // continue for free
        self.setupContinueForFreeLabelAction()
        
        
        
        
    }
    
    
    // close btn
    
    @IBAction func closeBtnAction(_ sender: Any) {
        self.closeProView()
    }
    
    
    // continue for free
    
    func setupContinueForFreeLabelAction(){
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleContinueForFreeTap))
        
        self.ContinueForFreeLabel.isUserInteractionEnabled = true
        self.ContinueForFreeLabel.addGestureRecognizer(tap)
        
        
        
    }
    
    @objc func handleContinueForFreeTap(){
        self.closeProView()
    }
    
    
    func closeProView(){
        self.dismiss(animated: true)
    }
    
}

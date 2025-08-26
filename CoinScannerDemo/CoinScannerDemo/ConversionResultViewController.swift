//
//  ConversionResultViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 25/08/2025.
//

import UIKit

class ConversionResultViewController: UIViewController {
    
    @IBOutlet weak var topView: UIView!
    
    @IBOutlet weak var resultView: UIView!
    @IBOutlet weak var messageView: UIView!
    @IBOutlet weak var messageLabel: UILabel!
    
    @IBOutlet weak var rateView: UIView!
    @IBOutlet weak var rateLabel: UILabel!
    
    @IBOutlet weak var doneView: UIView!
    
    var message : String!
    var rate : String!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        // top view
        self.makeRoundedView(view: topView)
        self.topView.layer.maskedCorners = [
            .layerMinXMaxYCorner,
            .layerMaxXMaxYCorner
        ]
        
        
        // result view
        self.makeRoundedView(view: resultView)
        self.makeRoundedView(view: messageView,radius: 15)
        self.makeRoundedView(view: rateView,radius: 15)
        
        
        // done btn view
        self.makeRoundedView(view: doneView, radius: 30)
        
        
        // main
        self.messageLabel.text = self.message
        self.rateLabel.text = self.rate
        
    }
    
    
    
    
    // make view rounded
    
    func makeRoundedView(view : UIView, radius : CGFloat = 25){
            view.layer.cornerRadius = radius
            view.layer.masksToBounds = true
    }
    
    
    // back btn
    
    
    @IBAction func backBtnAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    
    // done btn
    

    @IBAction func doneBtnAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    
    
    
}

//
//  CurrencyConverterViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 25/08/2025.
//

import UIKit

class CurrencyConverterViewController: UIViewController {
    
    
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var backBtn: UIButton!
    
    @IBOutlet weak var fromView: UIView!
    @IBOutlet weak var fromAmountTextField: UITextField!
    
    @IBOutlet weak var toView: UIView!
    
    @IBOutlet weak var convertView: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        
        // top view
        
        self.makeRoundedView(view: topView)
        self.topView.layer.maskedCorners = [
            .layerMinXMaxYCorner,
            .layerMaxXMaxYCorner
        ]
        
        
        // from view
        
        self.makeRoundedView(view: fromView)
        
        self.fromAmountTextField.layer.cornerRadius = 15
        self.fromAmountTextField.clipsToBounds = true
        
        
        fromAmountTextField.attributedPlaceholder = NSAttributedString(string: "eg: 120", attributes: [
            .foregroundColor : UIColor.systemGray
        ])
        
        
        // to view
        
        self.makeRoundedView(view: toView)
        
        // convert value view
        
        self.makeRoundedView(view: convertView, radius: 30)
        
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
    
    
    
    // convert value btn
    
    @IBAction func convertValueBtnAction(_ sender: Any) {
        let ConversionResultVC = self.storyboard?.instantiateViewController(withIdentifier: "ConversionResultViewController") as! ConversionResultViewController
        
        ConversionResultVC.modalPresentationStyle = .fullScreen
        
        self.present(ConversionResultVC, animated: true)
    }
    
    
}

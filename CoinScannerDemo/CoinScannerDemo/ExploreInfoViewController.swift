//
//  ExploreInfoViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 27/08/2025.
//

import UIKit

class ExploreInfoViewController: UIViewController {
    
    @IBOutlet weak var topView: UIView!
    
    @IBOutlet weak var coinImageView: UIImageView!
    @IBOutlet weak var coinDescTextView: UITextView!
    
    var image : UIImage!
    var desc : String!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        topView.layer.cornerRadius = 25
        
        self.coinImageView.image = image
        self.coinDescTextView.text = desc
        
        
        // text view
        coinDescTextView.layer.cornerRadius = 15
        
    }
    
    
    @IBAction func backBtnAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
}

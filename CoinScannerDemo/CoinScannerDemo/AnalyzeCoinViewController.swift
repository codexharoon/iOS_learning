//
//  AnalyzeCoinViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 16/08/2025.
//

import UIKit

class AnalyzeCoinViewController: UIViewController {
    
    
    @IBOutlet weak var mergedImageView: UIImageView!
    
    var mergedImage : UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        self.mergedImageView.image = self.mergedImage
    }

}

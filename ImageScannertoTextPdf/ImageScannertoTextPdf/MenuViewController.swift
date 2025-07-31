//
//  MenuViewController.swift
//  ImageScannertoTextPdf
//
//  Created by haroon on 24/07/2025.
//

import UIKit

class MenuViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.backgroundColor = .systemGray6
    }

    @IBAction func privacyPolicyBtnAction(_ sender: Any) {
        let urlString = "https://tstechnology.org/privacy.html"
        
        let url = URL(string: urlString)
        
        UIApplication.shared.open(url!)
    }
    
    
    @IBAction func termsUseBtnAction(_ sender: Any) {
        let urlString = "https://tstechnology.org/terms.html"
        
        let url = URL(string: urlString)
        
        UIApplication.shared.open(url!)
    }
}

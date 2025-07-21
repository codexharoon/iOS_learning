//
//  ViewController.swift
//  CustomFonts Practice
//
//  Created by haroon on 21/07/2025.
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet weak var myLabel: UILabel!
    
    @IBOutlet weak var myTextView: UITextView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        myLabel.font = .RobotoBold(size: 17)
        
        myTextView.font = .RobotoBold(size: 14)
    }


}


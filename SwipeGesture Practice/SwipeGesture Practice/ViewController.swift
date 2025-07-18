//
//  ViewController.swift
//  SwipeGesture Practice
//
//  Created by haroon on 18/07/2025.
//

import UIKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        let leftSwipeGesture = UISwipeGestureRecognizer(target: self, action: #selector(performLeftSwipe))
        
        leftSwipeGesture.direction = .left
        
        self.view.addGestureRecognizer(leftSwipeGesture)
    }
    
    
    @objc func performLeftSwipe(){
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "SecondViewController") as! SecondViewController
        
        self.present(vc,animated: true)
    }


}


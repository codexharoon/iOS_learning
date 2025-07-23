//
//  ViewController.swift
//  ProgressBar Practice
//
//  Created by haroon on 23/07/2025.
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet weak var progressView: UIProgressView!
    @IBOutlet weak var progressActionBtn: UIButton!
    
    var isProgressing = false
    var timer : Timer!
    var isRed : Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        progressView.progress = 0.0
    }
    
    

    @IBAction func progressBtnHandler(_ sender: UIButton) {
        
        if isProgressing {
            self.timer.invalidate()
            progressActionBtn.setTitle("Resume", for: .normal)
        }
        else{
            progressActionBtn.setTitle("Stop", for: .normal)
            
            progressView.progress = self.progressView.progress == 1.0 ? 0.0 : self.progressView.progress
            
            self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateProgress), userInfo: nil, repeats: true)
        }
        
        if isRed {
            self.progressView.tintColor = .red
//                self.progressView.progressViewStyle = .default
        }
        else {
            self.progressView.tintColor = .blue
//                self.progressView.progressViewStyle = .bar
        }
        
        self.isRed = !self.isRed
        isProgressing = !isProgressing
    }
    
    
    @objc func updateProgress(){
        
        if self.progressView.progress < 0.5 {
            self.progressView.progress += 0.1
        }
        else{
            self.progressView.progress += 0.01
        }
        
        self.progressView.setProgress(self.progressView.progress, animated: true)
        
        if self.progressView.progress == 1.0 {
            self.timer.invalidate()
            self.isProgressing = false
            self.isRed = false
            progressActionBtn.setTitle("Start", for: .normal)
        }
    }
    
}


//
//  CoinCollectionViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 03/09/2025.
//

import UIKit

class CoinCollectionViewController: UIViewController {

    
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var bottomView: UIView!
    
    
    @IBOutlet weak var homeBtn: UIButton!
    
    
    @IBOutlet weak var coinScannerImg: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        
        // top view
        
        self.topView.layer.cornerRadius = 25
        self.topView.layer.maskedCorners = [
            .layerMinXMaxYCorner,
            .layerMaxXMaxYCorner
        ]
        self.topView.clipsToBounds = true
        
        
        // coin scanner image view tap button
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleCoinScanImageTap))
        
        self.coinScannerImg.addGestureRecognizer(tap)
        self.coinScannerImg.isUserInteractionEnabled = true
        
        
        // coin scanner observer
        NotificationCenter.default.addObserver(self, selector: #selector(handleCoinScanner), name: .coinScanner, object: nil)
        
        
    }
    
    
    // handle coin scanner
    
    @objc func handleCoinScanner(notification : Notification){
        let identifyCoinVC = self.storyboard?.instantiateViewController(withIdentifier: "IdentifyCoinViewController") as! IdentifyCoinViewController
        
        let image = notification.userInfo?["image"] as! UIImage
        let coinData = notification.userInfo?["coinData"] as! AnalyzeCoinModel

        identifyCoinVC.mergedImage = image
        identifyCoinVC.coinData = coinData
        
        identifyCoinVC.modalPresentationStyle = .fullScreen

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            self.present(identifyCoinVC,animated: true)
        }
    }
    
    
    
    // home btn

    @IBAction func homeBtnAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    
    
    // coin scanner btn
    
    @objc func handleCoinScanImageTap(){
        self.goToCoinScannerVC()
    }
    
    
    func goToCoinScannerVC(){
        let coinScanVC = self.storyboard?.instantiateViewController(identifier: "CoinScannerViewController") as! CoinScannerViewController
        
        coinScanVC.modalPresentationStyle = .fullScreen
//        coinScanVC.delegate = self
        
        present(coinScanVC, animated: true)
    }
    
}

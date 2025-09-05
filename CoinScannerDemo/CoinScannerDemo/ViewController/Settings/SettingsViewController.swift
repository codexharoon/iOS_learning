//
//  SettingsViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 01/09/2025.
//

import UIKit

class SettingsViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var headerView: UIView!
    
    
    @IBOutlet weak var coinXLabel: UILabel!
    @IBOutlet weak var accessAllFeatureLabel: UILabel!
    @IBOutlet weak var proBtn: UIButton!
    
    @IBOutlet weak var collectionView: UICollectionView!
    let data : [SettingsModel] = SettingsModel.getSettingsData()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        self.makeRoundedView(views: [
            topView,
            headerView,
        ])
        
        
        // collection view
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        
        
        
        // observer
        
        NotificationCenter.default.addObserver(self, selector: #selector(handlePurchaseCheck), name: .purchaseCheck, object: nil)
        
        self.handlePurchaseCheck()
        
    }
    
    
    
    // purchase check
    
    @objc func handlePurchaseCheck(){
        if isPremiumUser(){
            self.accessAllFeatureLabel.isHidden = true
            self.proBtn.isUserInteractionEnabled = false
            
            let isPad = UIDevice.current.userInterfaceIdiom == .pad
            let fontSize : CGFloat = isPad ? 80 : 40
            self.coinXLabel.font = UIFont.systemFont(ofSize: fontSize, weight: .bold)
            
            
        }else{
            self.accessAllFeatureLabel.isHidden = false
            self.proBtn.isUserInteractionEnabled = true
        }
    }
    
    
    @IBAction func proBttnAction(_ sender: Any) {
        self.showProVC()
    }
    
    
    // make view rounded
    
    func makeRoundedView(views : [UIView], radius : CGFloat = 25){
        for view in views {
            view.layer.cornerRadius = radius
            view.layer.masksToBounds = true
        }
    }
    
    
    // back btn
    
    @IBAction func backBtnAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    
    
    
    // collection view
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SettingsCollectionViewCell", for: indexPath) as! SettingsCollectionViewCell
        
        let item = self.data[indexPath.item]
        
        cell.imageView.image = UIImage(named: item.imgName)
        cell.titleLabel.text = item.title
        
        return cell
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        
        let height : CGFloat = isPad ? 80 : 60
        let width : CGFloat = collectionView.frame.width
        
//        let height : CGFloat = collectionView.frame.height / 4 - 10
//        let width : CGFloat = collectionView.frame.width - 10
        
        
        return CGSize(width: width, height: height)
    }
    
    
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        switch indexPath.item {
        case 0:
            if let url = URL(string: "https://apps.apple.com/app/" + appId) {
                UIApplication.shared.open(url)
            }
            
        case 1:
            if let url = URL(string: privacyPolicyURL) {
                UIApplication.shared.open(url)
            }
            
        case 2:
            if let url = URL(string: contactusURL) {
                UIApplication.shared.open(url)
            }
            
        case 3:
            if let url = URL(string: termsNcondition) {
                UIApplication.shared.open(url)
            }
            
        default:
            print("default")
            break
                
        }
        
    }
    
    
    
    // show pro vc
    
    func showProVC(){
        let ProViewController = self.storyboard?.instantiateViewController(withIdentifier: "ProViewController") as! ProViewController
        
        ProViewController.modalPresentationStyle = .fullScreen
        
        self.present(ProViewController, animated: true)
    }
    
    
    
}

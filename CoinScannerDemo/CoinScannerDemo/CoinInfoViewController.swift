//
//  CoinInfoViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 20/08/2025.
//

import UIKit

class CoinInfoViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate,UICollectionViewDelegateFlowLayout {

    @IBOutlet weak var coinInfoBtnView: UIView!
    
    @IBOutlet weak var collectBtn: UIButton!
    
    @IBOutlet weak var docBtn: UIButton!
    
    @IBOutlet weak var shareBtn: UIButton!
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    var coinData = mapToAnalyzeCoinDataModel(from: AnalyzeCoinModel.dummy())
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        
        // collection view
        collectionView.delegate = self
        collectionView.dataSource = self
        
        
        // coin info btn view
        
        self.coinInfoBtnView.clipsToBounds = true
        self.coinInfoBtnView.layer.cornerRadius = 35
        self.coinInfoBtnView.layer.maskedCorners = [
            .layerMinXMinYCorner,
            .layerMaxXMinYCorner
        ]
        
        
        // collect btn
        
        self.collectBtn.layer.cornerRadius = 25
        self.collectBtn.layer.masksToBounds = true
        
        
        // doc btn
        self.docBtn.layer.borderColor = UIColor.button.cgColor
        self.docBtn.layer.borderWidth = 2
        self.docBtn.layer.cornerRadius = self.docBtn.frame.height / 2
        self.docBtn.layer.masksToBounds = true
        
        // share btn
        self.shareBtn.layer.borderColor = UIColor.button.cgColor
        self.shareBtn.layer.borderWidth = 2
        self.shareBtn.layer.cornerRadius = self.shareBtn.frame.height / 2
        self.shareBtn.layer.masksToBounds = true
        
    }
    
    
    
    // collection view
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return coinData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "mcell", for: indexPath) as! CoinInfoCollectionViewCell
        
        let mainSection = coinData[indexPath.item]
        
        cell.mainSectionLabel.text = mainSection.title
        cell.subSections = mainSection.subSections
        
        cell.mainSectionCollectionView.reloadData()
        return cell
    }
    
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//        return CGSize(width: 353, height: 447)
//    }
    
    
    
    // collect btn
    
    @IBAction func collectBtnAction(_ sender: Any) {
    }
    
    // doc btn
    
    @IBAction func docBtnAction(_ sender: Any) {
    }
    
    // share btn
    
    @IBAction func shareBtnAction(_ sender: Any) {
    }
}

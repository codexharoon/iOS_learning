//
//  CoinCollectionViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 03/09/2025.
//

import UIKit
import SVProgressHUD

class CoinCollectionViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var bottomView: UIView!

    @IBOutlet weak var noCollectionView: UIView!
    
    @IBOutlet weak var homeBtn: UIButton!
    @IBOutlet weak var coinScannerImg: UIImageView!
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    var coinCollections : [CoinCollection] = []
    
    
    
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
        
        
        
        // collection view
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        
        
        // coin scanner observer
        NotificationCenter.default.addObserver(self, selector: #selector(handleCoinScanner), name: .coinScanner, object: nil)
        
        
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.loadData()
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
        
        present(coinScanVC, animated: true)
    }
    
    
    
    // collection view
    
    
    // load data
    
    func loadData(){
        SVProgressHUD.show()
        
        let data = Manager.shared.fetchAllCoinCollectionData()
        
        DispatchQueue.main.async {
            self.coinCollections = data
            self.checkForNoCollectionData()
            self.collectionView.reloadData()
        }
        
        SVProgressHUD.dismiss()
    }
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.coinCollections.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CoinCollectionCollectionViewCell", for: indexPath) as! CoinCollectionCollectionViewCell
        
        let data = self.coinCollections[indexPath.item]
        
        if let imageData = data.imageData {
            let image = UIImage(data: imageData)
            cell.imageView.image = image
        }
        
        if let country = data.country,
           let year = data.yearOfIssue,
           let edgeType = data.edgeType {
            
            cell.countryLabel.text = country
            let yearPlusEdge = year + ", " + edgeType
            cell.yearPlusEdgeLabel.text = yearPlusEdge
        }
        
        return cell
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        
        let height : CGFloat = isPad ? 300 : 200
        let width : CGFloat = collectionView.frame.width
        
        return CGSize(width: width, height: height)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let data = self.coinCollections[indexPath.item]
        
        guard let imageData = data.imageData,
              let country = data.country,
              let yearOfIssueString = data.yearOfIssue,
              let coinTypeString = data.coinType,
              let edgeTypeString = data.edgeType,
              let alignmentString = data.alignment,
              let diameterString = data.diameter,
              let inscriptionString = data.inscription,
              let yearOfMintingString = data.yearOfMinting,
              let monogramString = data.monogram,
              let calligraphyString = data.calligraphy,
              let historyString = data.history
              
        else { return }
        
        let image = UIImage(data: imageData)
        
        let obverse : Obverse = Obverse(inscription: inscriptionString, yearOfMinting: yearOfMintingString)
        
        let reverse : Reverse = Reverse(monogram: monogramString, calligraphy: calligraphyString)
        
        let analysis : Analysis = Analysis(country: country, yearOfIssue: yearOfIssueString, coinType: coinTypeString, edgeType: edgeTypeString, alignment: alignmentString, diameter: diameterString,obverse: obverse,reverse: reverse,history: historyString)
        
        let coinData : AnalyzeCoinModel = AnalyzeCoinModel(success: true, analysis: analysis, timestamp: "")
        
        
        self.showIdentityVC(image: image!, coinData: coinData, coinCollectionData: data)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return CGFloat(30)
    }
    
    
    
    // check for no collection data
    func checkForNoCollectionData(){
        if self.coinCollections.count == 0 {
            self.noCollectionView.isHidden = false
            self.collectionView.isHidden = true
        }else{
            self.noCollectionView.isHidden = true
            self.collectionView.isHidden = false
        }
    }
    
    
    // show identity coin vc
    
    func showIdentityVC(image : UIImage , coinData : AnalyzeCoinModel, coinCollectionData : CoinCollection){
        let identifyCoinVC = self.storyboard?.instantiateViewController(withIdentifier: "IdentifyCoinViewController") as! IdentifyCoinViewController

        identifyCoinVC.mergedImage = image
        identifyCoinVC.coinData = coinData
        identifyCoinVC.coinCollectionData = coinCollectionData
        identifyCoinVC.isComingFromCoinCollection = true
        
        identifyCoinVC.modalPresentationStyle = .fullScreen

        self.present(identifyCoinVC,animated: true)
    }
    
}

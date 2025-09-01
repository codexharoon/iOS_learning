//
//  ExploreCoinViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 27/08/2025.
//

import UIKit

class ExploreCoinViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, ExploreCoinCollectionViewCellDelegate, UICollectionViewDelegateFlowLayout {

    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var proBtn: UIButton!
    @IBOutlet weak var topView: UIView!
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    var coins : [Coin] = []
    let coinbtnut : [String] = ["coin info"]
    var selecteditem: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        // top view
        
        self.makeRoundedView(view: topView)
        self.topView.layer.maskedCorners = [
            .layerMinXMaxYCorner,
            .layerMaxXMaxYCorner
        ]
        
        // collection view
        
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        
        
        // main
        
        self.loadData()
        
        
        // purchase check observer
        NotificationCenter.default.addObserver(self, selector: #selector(handlePurchaseCheck), name: .purchaseCheck, object: nil)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.handlePurchaseCheck()
    }
    
    
    @objc func handlePurchaseCheck(){
        if isPremiumUser(){
            self.proBtn.isHidden = true
        }
        else{
            self.proBtn.isHidden = false
        }
        
        self.collectionView.reloadData()
    }
    
    
    // make view rounded
    
    func makeRoundedView(view : UIView, radius : CGFloat = 25){
            view.layer.cornerRadius = radius
            view.layer.masksToBounds = true
    }
    
    
    // back btn
    
    @IBAction func backBtnAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    
    // pro btn
    
    @IBAction func proBtnAction(_ sender: Any) {
        self.showProVC()
    }
    
    
    // load data
    
    func loadData(){
        if let url = Bundle.main.url(forResource: "Coins", withExtension: "json"){
            do{
                let data = try Data(contentsOf: url)
                let decoded = try JSONDecoder().decode(CoinData.self, from: data)
                
                DispatchQueue.main.async {
                    self.coins = decoded.coins
                    self.collectionView.reloadData()
                }
            }
            catch let error {
                print("unable to load the coins data...",error.localizedDescription)
            }
        }
    }
    
    
    
    // collection view
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return coins.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "exploreCell", for: indexPath) as! ExploreCoinCollectionViewCell
        
        let data = coins[indexPath.item]
        
        cell.titleLabel.text = data.title
        cell.subTitleLabel.text = data.subtitle
        cell.coinImageView.image = UIImage(named: data.image)
        
        if !data.isFree && !isPremiumUser(){
            cell.ProImage.image = UIImage(named: "proimage")
            cell.coinInfoBtn.isEnabled = false
        }
        else{
            cell.ProImage.image = nil
            cell.coinInfoBtn.isEnabled = true
            cell.delegate = self
        }
       
        return cell
    }
    
    // coin info btn tap
    
    func didTapCoinInfoButton(for cell: ExploreCoinCollectionViewCell) {
        let indexPath = self.collectionView.indexPath(for: cell)!
        
        let data = self.coins[indexPath.item]
        
        self.showExplporeInfoVC(data: data)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        
        let data = self.coins[indexPath.item]
        
        if !data.isFree && !isPremiumUser(){
            self.showProVC()
        }
        else{
            self.showExplporeInfoVC(data: data)
        }
        
    }
    
    
    // cell size
    
    func collectionView(_ collectionView: UICollectionView,layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let isIpad = UIDevice.current.userInterfaceIdiom == .pad
        
        let height: CGFloat = isIpad ? 350 : 200
        let width: CGFloat = collectionView.frame.width
        
        return CGSize(width: width, height: height)
    }
    
    // spacing
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        let isIpad = UIDevice.current.userInterfaceIdiom == .pad
        
        return isIpad ? 30 : 20
    }
    
    
    // show explore info vc
    
    func showExplporeInfoVC(data : Coin){
        let exploreInfoVC = self.storyboard?.instantiateViewController(withIdentifier: "ExploreInfoViewController") as! ExploreInfoViewController
        
        exploreInfoVC.modalPresentationStyle = .fullScreen
        
        exploreInfoVC.image = UIImage(named: data.image)
        exploreInfoVC.desc = data.description
        
        self.present(exploreInfoVC, animated: true)
    }
    
    
    // show pro vc
    
    func showProVC(){
        let ProViewController = self.storyboard?.instantiateViewController(withIdentifier: "ProViewController") as! ProViewController
        
        ProViewController.modalPresentationStyle = .fullScreen
        
        self.present(ProViewController, animated: true)
    }


}

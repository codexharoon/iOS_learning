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
        
        cell.delegate = self
        
        let data = coins[indexPath.row]
        
        cell.titleLabel.text = data.title
        cell.subTitleLabel.text = data.subtitle
        cell.coinImageView.image = UIImage(named: data.image)
       
        return cell
    }
    
    
    func didTapCoinInfoButton(for cell: ExploreCoinCollectionViewCell) {
        let indexPath = self.collectionView.indexPath(for: cell)!
        
        let data = self.coins[indexPath.row]
        
        let exploreInfoVC = self.storyboard?.instantiateViewController(withIdentifier: "ExploreInfoViewController") as! ExploreInfoViewController
        
        exploreInfoVC.modalPresentationStyle = .fullScreen
        
        exploreInfoVC.image = UIImage(named: data.image)
        exploreInfoVC.desc = data.description
        
        self.present(exploreInfoVC, animated: true)
    }
    
    
    func collectionView(_ collectionView: UICollectionView,layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let isIpad = UIDevice.current.userInterfaceIdiom == .pad
        
        let height: CGFloat = isIpad ? 350 : 200
        let width: CGFloat = collectionView.frame.width
        
        return CGSize(width: width, height: height)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        let isIpad = UIDevice.current.userInterfaceIdiom == .pad
        
        return isIpad ? 30 : 20
    }


}

//
//  HomeViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 21/08/2025.
//

import UIKit
import Alamofire

class HomeViewController: UIViewController, CoinScannerDelegate, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout,ExploreCoinCollectionViewCellDelegate {
    
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var proBtn: UIButton!
    @IBOutlet weak var settingsBtn: UIButton!
    
    
    @IBOutlet weak var identifyCoinBtn: UIButton!
    
    
    @IBOutlet weak var currencyConversionView: UIView!
    @IBOutlet weak var currencyConversionBtn: UIImageView!
    
    
    @IBOutlet weak var seeAllLabel: UILabel!
    @IBOutlet weak var exploreCoinCollectionView: UICollectionView!
    var coins : [Coin] = []
    
    
    @IBOutlet weak var coinScannerImg: UIImageView!
    
    var showpremium = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        // header view
        
        self.headerView.layer.cornerRadius = 25
        self.headerView.layer.maskedCorners = [
            .layerMinXMaxYCorner,
            .layerMaxXMaxYCorner
        ]
        self.headerView.clipsToBounds = true
        
        
        // identify coin
        
        self.identifyCoinBtn.layer.cornerRadius = 25
        self.identifyCoinBtn.layer.masksToBounds = true
        
        
        // currency conversion
        
        self.setupCurrencyCoinViewUI()
        
        
        // see all
        
        let seeAllTap = UITapGestureRecognizer(target: self, action: #selector(handleSeeAllTap))
        
        self.seeAllLabel.addGestureRecognizer(seeAllTap)
        self.seeAllLabel.isUserInteractionEnabled = true
        
        
        // explore coin collection view
        
        self.exploreCoinCollectionView.delegate = self
        self.exploreCoinCollectionView.dataSource = self
        
        self.loadData()
        
        
        // coin scanner image view tap button
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleCoinScanImageTap))
        
        self.coinScannerImg.addGestureRecognizer(tap)
        self.coinScannerImg.isUserInteractionEnabled = true
        
        
        
        // observer
        NotificationCenter.default.addObserver(self, selector: #selector(handlePurchaseCheck), name: .purchaseCheck, object: nil)
        
//        self.handlePurchaseCheck()
        
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !isPremiumUser() && showpremium {
            showpremium = false
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                self.showProVC()
            }
        }
        
        self.handlePurchaseCheck()
    }
    
    
    @objc func handlePurchaseCheck(){
        if isPremiumUser(){
            proBtn.isHidden = true
        }else {
            proBtn.isHidden = false
        }
        
        self.exploreCoinCollectionView.reloadData()
    }
    
    
    
    // pro btn
    
    @IBAction func proBtnAction(_ sender: Any) {
        
        self.showProVC()
    }
    
    
    // settings btn
    
    
    @IBAction func settingsBtnAction(_ sender: Any) {
        let SettingsVC = self.storyboard?.instantiateViewController(withIdentifier: "SettingsViewController") as! SettingsViewController
        
        SettingsVC.modalPresentationStyle = .fullScreen
        
        self.present(SettingsVC, animated: true)
    }
    
    
    // handle coin scanner
    
    
    func getMergedCoinImage(image: UIImage) {
        let count = UserDefaults.standard.integer(forKey: UserDefKeys.coinScanCount)
        
        if isPremiumUser() {
            self.getCoinData(image: image)
        }else{
            if count < 2 {
                self.getCoinData(image: image)
            }
            else {
                self.showProVC()
            }
        }
        
    }
    
    // api call
    
    func getCoinData(image : UIImage){
        
        DispatchQueue.main.async {
            self.showBlurLoading()
        }
        
        let url = "https://api-uqm7bmjpbq-uc.a.run.app/coin/analyze-coin"
        
        guard let imageData = image.jpegData(compressionQuality: 0.4) else {
            print("no image data")
            return
        }
        
        AF.upload(multipartFormData: {formData in
            formData.append(imageData, withName: "image",fileName: "coin.jpeg",mimeType: "image/jpeg")
            
        }, to: url)
        .validate(statusCode: 200..<300)
        .responseDecodable(of : Either<AnalyzeCoinModel,AnalyzeCoinFailureModel>.self){
            response in
            
            self.removeBlurLoading()
            
            switch response.result {
                case .success(let result):
                
                // save free scan in userDeafult
                let count = UserDefaults.standard.integer(forKey: UserDefKeys.coinScanCount)
                UserDefaults.standard.set(count+1, forKey: UserDefKeys.coinScanCount)
                
                    if let analyzeCoinResult = result.asFirst{
                        
                        if analyzeCoinResult.success{
                            print(analyzeCoinResult)
                            
                            let identifyCoinVC = self.storyboard?.instantiateViewController(withIdentifier: "IdentifyCoinViewController") as! IdentifyCoinViewController
                
                            identifyCoinVC.mergedImage = image
                            identifyCoinVC.coinData = analyzeCoinResult
                            identifyCoinVC.modalPresentationStyle = .fullScreen
                
                            self.present(identifyCoinVC,animated: true)
                            
                        }
                        else {
                            DispatchQueue.main.async {
                                self.showAlert()
                            }
                        }
                    }
                    else if let analyzeCoinFailureModelResult = result.asSecond{
                        
                        if analyzeCoinFailureModelResult.success{
                            print(analyzeCoinFailureModelResult)
                            
                            DispatchQueue.main.async{
                                self.showAlert(mesage: analyzeCoinFailureModelResult.analysis.rawResponse)
                            }
                        }
                        else {
                            DispatchQueue.main.async {
                                self.showAlert()
                            }
                        }
                    }
                
                case .failure(let error):
                    if let urlError = error.underlyingError as? URLError{
                        switch urlError.code {
                        case .notConnectedToInternet:
                            DispatchQueue.main.async {
                                self.showAlert(title: "No Internet",mesage: "Check your internet connection!")
                            }
                        
                        case .timedOut:
                            DispatchQueue.main.async{
                                self.showAlert(title: "Request Timeout",mesage: "Check your internet connection!")
                            }
                        
                        case .cannotFindHost, .cannotConnectToHost:
                            DispatchQueue.main.async{
                                self.showAlert(title: "Host unreachable",mesage: "Something went wrong...")
                            }
                        
                        default:
                            print("error",error.localizedDescription)
                            DispatchQueue.main.async {
                                self.showAlert(title: "Something went wrong",mesage: "unable to reach to the server...")
                            }
                        }
                    }
                
                else if let httpStatusCode = response.response?.statusCode{
                    print(httpStatusCode)
                    switch httpStatusCode{
                    case 400:
                        DispatchQueue.main.async {
                            self.showAlert(mesage: "Bad Request")
                        }
                    case 401:
                        DispatchQueue.main.async {
                            self.showAlert(mesage: "Unauthorized attempt")
                        }
                    case 404:
                        DispatchQueue.main.async {
                            self.showAlert(mesage: "Not found")
                        }
                    case 500..<599:
                        DispatchQueue.main.async {
                            self.showAlert(mesage: "unable to reach to the server...")
                        }
                    default:
                        print(httpStatusCode)
                    }
                }
            }
            
        }
    }
    
    
    func showAlert(title : String = "Alert",mesage : String = "no coin related information found!"){
        let alert = UIAlertController(title: title, message: mesage, preferredStyle: .alert)
    
        alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: {_ in
            self.dismiss(animated: true)
        }))
    
        self.present(alert,animated: true)
    
    }
    
    
    func showBlurLoading(){
        let blurEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        let blurEffectView = UIVisualEffectView(effect: blurEffect)
        
        blurEffectView.frame = self.view.bounds
        blurEffectView.autoresizingMask = [.flexibleWidth,.flexibleHeight]
        blurEffectView.tag = 999
        
        
        let activityIndicator = UIActivityIndicatorView()
        activityIndicator.color = .button
        activityIndicator.center = blurEffectView.contentView.center
        activityIndicator.style = .large
        activityIndicator.startAnimating()
        
        blurEffectView.contentView.addSubview(activityIndicator)
        
        self.view.addSubview(blurEffectView)
    }
    
    func removeBlurLoading(){
        if let blurView = self.view.viewWithTag(999){
            blurView.removeFromSuperview()
        }
    }
    
    
    
    // identify coin
    
    
    @IBAction func identifyCoinBtnAction(_ sender: Any) {
        self.goToCoinScannerVC()
    }
    
    
    @objc func handleCoinScanImageTap(){
        self.goToCoinScannerVC()
    }
    
    
    func goToCoinScannerVC(){
        let coinScanVC = self.storyboard?.instantiateViewController(identifier: "CoinScannerViewController") as! CoinScannerViewController
        
        coinScanVC.modalPresentationStyle = .fullScreen
        coinScanVC.delegate = self
        
        present(coinScanVC, animated: true)
    }
    
    
    
    // currency coin
    
    func setupCurrencyCoinViewUI(){
        self.currencyConversionView.layer.cornerRadius = 35
        self.currencyConversionView.layer.borderColor = UIColor.button.cgColor
        self.currencyConversionView.layer.borderWidth = 2
        self.currencyConversionView.layer.masksToBounds = true
        
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleCurrencyConversionImageTap))
        
        self.currencyConversionBtn.addGestureRecognizer(tap)
        self.currencyConversionBtn.isUserInteractionEnabled = true
    }
    
    
    @objc func handleCurrencyConversionImageTap(){
        
        let CurrencyConverterVC = self.storyboard?.instantiateViewController(withIdentifier: "CurrencyConverterViewController") as! CurrencyConverterViewController
        
        CurrencyConverterVC.modalPresentationStyle = .fullScreen
        
        self.present(CurrencyConverterVC, animated: true)
    }
    
    
    
    
    // see all
    
    @objc func handleSeeAllTap(){
        
        let exploreCoinVC = self.storyboard?.instantiateViewController(withIdentifier: "ExploreCoinViewController") as! ExploreCoinViewController
        
        exploreCoinVC.modalPresentationStyle = .fullScreen
        
        self.present(exploreCoinVC, animated: true)
        
    }
    
    
    // explore coin collection view
    
    // load data
    
    func loadData(){
        if let url = Bundle.main.url(forResource: "Coins", withExtension: "json"){
            do{
                let data = try Data(contentsOf: url)
                let decoded = try JSONDecoder().decode(CoinData.self, from: data)
                
                DispatchQueue.main.async {
                    self.coins = Array(decoded.coins[0..<2])
                    self.exploreCoinCollectionView.reloadData()
                }
            }
            catch let error {
                print("unable to load the coins data...",error.localizedDescription)
            }
        }
    }
    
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
        let indexPath = self.exploreCoinCollectionView.indexPath(for: cell)!
        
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
        
        let height: CGFloat = collectionView.frame.height
        let width: CGFloat = isIpad ? 600 : 300
        
        return CGSize(width: width, height: height)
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

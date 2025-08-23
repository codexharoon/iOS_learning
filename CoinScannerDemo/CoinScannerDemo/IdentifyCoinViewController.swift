//
//  IdentifyCoinViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 21/08/2025.
//

import UIKit
import Alamofire

class IdentifyCoinViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var backBtn: UIButton!
    
    @IBOutlet weak var mergedImageView: UIImageView!
    var mergedImage : UIImage?
    
    @IBOutlet weak var coinNameView: UIView!
    @IBOutlet weak var coinNameLabel: UILabel!
    
    
    @IBOutlet weak var infoView: UIView!
    @IBOutlet weak var infoCollectionView: UICollectionView!
    var infoData : [RowModel] = []
    
    
    @IBOutlet weak var coinInfoView: UIView!

    @IBOutlet weak var obverseView: UIView!
    @IBOutlet weak var inscriptionView: UIView!
    @IBOutlet weak var inscriptionLabel: UILabel!
    
    @IBOutlet weak var mintingLabel: UILabel!
    
    @IBOutlet weak var reverseView: UIView!
    @IBOutlet weak var monogramView: UIView!
    @IBOutlet weak var monogramLabel: UILabel!
    @IBOutlet weak var calligraphyLabel: UILabel!
    
    
    @IBOutlet weak var historyView: UIView!
    @IBOutlet weak var historyTextView: UITextView!
    
    
    @IBOutlet weak var coinInfoBtnView: UIView!
    @IBOutlet weak var collectBtn: UIButton!
    @IBOutlet weak var docBtn: UIButton!
    @IBOutlet weak var shareBtn: UIButton!
    
    var activityIndicator : UIActivityIndicatorView!
    

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        // top view
        
        self.topView.layer.cornerRadius = 25
        self.topView.layer.maskedCorners = [
            .layerMaxXMaxYCorner,
            .layerMinXMaxYCorner
        ]
        
        // loading
        activityIndicator = UIActivityIndicatorView()
        activityIndicator.color = .button
        activityIndicator.center = self.view.center
        activityIndicator.style = .large
        activityIndicator.hidesWhenStopped = true
        self.view.addSubview(activityIndicator)
        self.view.bringSubviewToFront(activityIndicator)
        
        // main
        
        self.mergedImageView.image = self.mergedImage
        self.getCoinData()
        
        
        // all rounded views
        
        self.createViewAccourdingToMyStyle(views: [
            self.coinNameView,
            self.infoView,
            self.coinInfoView,
            self.obverseView,
            self.inscriptionView,
            self.reverseView,
            self.monogramView,
            self.historyView
        ])
        
        
        // info collection view
        
        self.infoCollectionView.delegate = self
        self.infoCollectionView.dataSource = self
        
        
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
        self.createCircleBtnWithBorderColor(btn: self.docBtn)
        
        // share btn
        self.createCircleBtnWithBorderColor(btn: self.shareBtn)
        
    }
    
    
    
    // api call
    
    func getCoinData(){
        DispatchQueue.main.async {
            self.activityIndicator.startAnimating()
            self.view.isUserInteractionEnabled = false
        }
        
        let url = "https://api-uqm7bmjpbq-uc.a.run.app/coin/analyze-coin"
        
        guard let imageData = self.mergedImage?.jpegData(compressionQuality: 0.4) else {
            print("no image data")
            return
        }
        
        AF.upload(multipartFormData: {formData in
            formData.append(imageData, withName: "image",fileName: "coin.jpeg",mimeType: "image/jpeg")
            
        }, to: url)
        .validate(statusCode: 200..<300)
        .responseDecodable(of : Either<AnalyzeCoinModel,AnalyzeCoinFailureModel>.self){
            response in
            
            self.activityIndicator.stopAnimating()
            self.view.isUserInteractionEnabled = true
            
            switch response.result {
                case .success(let result):
                    if let analyzeCoinResult = result.asFirst{
                        
                        if analyzeCoinResult.success{
                            print(analyzeCoinResult)
                            
                            self.infoData = mapCoinDataToInfoRowModel(coinData: analyzeCoinResult)
                            
                            let analysis = analyzeCoinResult.analysis
                            
                            DispatchQueue.main.async {
                                self.coinNameLabel.text = analysis.country
                                
                                self.infoCollectionView.reloadData()
                                
                                self.inscriptionLabel.text = analysis.obverse.inscription
                                self.mintingLabel.text = analysis.obverse.yearOfMinting
                                self.monogramLabel.text = analysis.reverse.monogram
                                self.calligraphyLabel.text = analysis.reverse.calligraphy
                                self.historyTextView.text = analysis.history
                            }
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
    
    
    
    // info collection view
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        infoData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "infocell", for: indexPath) as! InfoCollectionViewCell
        
        let data = self.infoData[indexPath.item]
        
        cell.keyLabel.text = data.key
        cell.keyLabel.textColor = .white
        
        
        cell.valueLabel.text = data.value
        cell.valueLabel.textColor = .button
        
        if indexPath.item % 2 == 0{
            cell.keyValueView.backgroundColor = .primary
            cell.keyValueView.layer.cornerRadius = 15
            cell.keyValueView.layer.masksToBounds = true
        }
        else{
            cell.keyValueView.backgroundColor = .secondary
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: 60)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return CGFloat(0)
    }
    
    
    func createViewAccourdingToMyStyle(views : [UIView]){
        
        for view in views {
            view.layer.cornerRadius = 15
            view.layer.masksToBounds = true
        }
        
    }
    
    
    func createCircleBtnWithBorderColor(btn : UIButton){
        btn.layer.borderColor = UIColor.button.cgColor
        btn.layer.borderWidth = 2
        btn.layer.cornerRadius = btn.frame.height / 2
        btn.layer.masksToBounds = true
    }
    
    
    // back btn
    
    
    @IBAction func backBtnAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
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

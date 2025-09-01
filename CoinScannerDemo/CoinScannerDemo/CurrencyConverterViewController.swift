//
//  CurrencyConverterViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 25/08/2025.
//

import UIKit
import iOSDropDown
import Alamofire

class CurrencyConverterViewController: UIViewController {
    
    
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var backBtn: UIButton!
    
    @IBOutlet weak var fromView: UIView!
    @IBOutlet weak var fromAmountTextField: UITextField!
    @IBOutlet weak var fromCurrencyDropDown: DropDown!
    
    
    @IBOutlet weak var toView: UIView!
    
    @IBOutlet weak var toCurrencyDropDown: DropDown!
    
    @IBOutlet weak var convertView: UIView!
    
    var displayCodes : [String] = []
    var currenciesCodes : [String] = []
    
    var fromCurrencyCode : String!
    var toCurrencyCode : String!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        
        // top view
        
        self.makeRoundedView(view: topView)
        self.topView.layer.maskedCorners = [
            .layerMinXMaxYCorner,
            .layerMaxXMaxYCorner
        ]
        
        
        // from view
        
        self.makeRoundedView(view: fromView)
        
        self.fromAmountTextField.layer.cornerRadius = 15
        self.fromAmountTextField.clipsToBounds = true
        
        
        fromAmountTextField.attributedPlaceholder = NSAttributedString(string: "eg: 120", attributes: [
            .foregroundColor : UIColor.systemGray
        ])
        
        
        // to view
        
        self.makeRoundedView(view: toView)
        
        // convert value view
        
        self.makeRoundedView(view: convertView, radius: 30)
        
        
        
        // main
        
        self.loadData()
        self.setupFromCurrencyDropDown()
        self.setupToCurrencyDropDown()
        
        
        // handle keyboard
        
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        
        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneBtn = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(donePressed))
        
        toolbar.items = [
            flexibleSpace,
            doneBtn
        ]
        
        fromAmountTextField.inputAccessoryView = toolbar
    }
    
    
    // make view rounded
    
    func makeRoundedView(view : UIView, radius : CGFloat = 25){
            view.layer.cornerRadius = radius
            view.layer.masksToBounds = true
    }
    
    
    // load currencies code data
    func loadData(){
        if let url = Bundle.main.url(forResource: "Countries", withExtension: "json"){
            do{
                let data = try Data(contentsOf: url)
                let decoded = try JSONDecoder().decode(CountriesResponse.self, from: data)
                
                self.displayCodes = decoded.countries.country.map({
                    "\($0.countryName) - \($0.currencyCode)"
                })
                
                self.currenciesCodes = decoded.countries.country.map{
                    $0.currencyCode
                }
                
            }
            catch let error {
                print("failed to load currencies data",error.localizedDescription)
            }
        }
    }
    
    
    func setupFromCurrencyDropDown(){
        fromCurrencyDropDown.optionArray = self.displayCodes
        
        fromCurrencyDropDown.layer.cornerRadius = 15
        fromCurrencyDropDown.layer.masksToBounds = true
        
        fromCurrencyDropDown.textColor = .white
        
        fromCurrencyDropDown.attributedPlaceholder = NSAttributedString(string: "Select Currency", attributes: [NSAttributedString.Key.foregroundColor: UIColor.white])
        
        fromCurrencyDropDown.didSelect(completion: {displayCode , index , id in
            self.fromCurrencyDropDown.text = displayCode
            self.fromCurrencyCode = self.currenciesCodes[index]
        })
        
        fromCurrencyDropDown.listDidDisappear(completion: {
            self.view.endEditing(true)
        })


    }
    
    
    func setupToCurrencyDropDown(){
        toCurrencyDropDown.optionArray = self.displayCodes
        
        toCurrencyDropDown.layer.cornerRadius = 15
        toCurrencyDropDown.layer.masksToBounds = true
        
        toCurrencyDropDown.textColor = .white
        
        toCurrencyDropDown.attributedPlaceholder = NSAttributedString(string: "Select Currency", attributes: [NSAttributedString.Key.foregroundColor: UIColor.white])
        
        toCurrencyDropDown.didSelect(completion: {displayCode , index , id in
            self.toCurrencyDropDown.text = displayCode
            self.toCurrencyCode = self.currenciesCodes[index]
        })
        
        toCurrencyDropDown.listDidDisappear(completion: {
            self.view.endEditing(true)
        })
    }
    
    
    
    // back btn
    
    @IBAction func backBtnAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    
    
    // convert value btn
    
    @IBAction func convertValueBtnAction(_ sender: Any) {
        let count = UserDefaults.standard.integer(forKey: UserDefKeys.currencyConvertCount)
        
        if isPremiumUser(){
            self.convertCurrencyApiCall()
        }else{
            
            if count < 2 {
                self.convertCurrencyApiCall()
            }
            else{
                self.showProVC()
            }
        }
        
    }
    
    
    
    // api call for convert
    
    func convertCurrencyApiCall(){
        
        guard let from = fromCurrencyCode, !from.isEmpty ,
              let to = toCurrencyCode , !to.isEmpty ,
              let amount = fromAmountTextField.text, !amount.isEmpty
        else {
            self.showAlert(mesage: "Please fill all fields Correctly")
            print("Please fill all fields Correctly")
            return
        }
        
        guard let doubleAmount = Double(amount), amount.count <= 10
        else {
            self.showAlert(mesage: "Please enter valid amount")
            print("Please enter valid amount")
            return
        }
        
        let url = "https://api-uqm7bmjpbq-uc.a.run.app/convert"
        
        let currencyConverterModel = CurrencyConverterModel(from: fromCurrencyCode, to: toCurrencyCode, amount: doubleAmount)
        
        do {
            let encodedData = try JSONEncoder().encode(currencyConverterModel)
            
            var request = try URLRequest(url: url, method: .post, headers: [
                "Content-Type" : "application/json"
            ])
            
            request.httpBody = encodedData
            
            self.showBlurLoading()
            
            AF.request(
                request
            )
            .validate()
            .responseDecodable(of: CurrencyConverterResponse.self) {response in
                
                self.removeBlurLoading()
                
                // save free convert in userDeafult
                
                let count = UserDefaults.standard.integer(forKey: UserDefKeys.currencyConvertCount)
                
                UserDefaults.standard.set(count+1, forKey: UserDefKeys.currencyConvertCount)
                
                switch response.result {
                case .success(let data):
                    
                    print(data)
                    
                    let ConversionResultVC = self.storyboard?.instantiateViewController(withIdentifier: "ConversionResultViewController") as! ConversionResultViewController
                    
                    ConversionResultVC.modalPresentationStyle = .fullScreen
                    
                    ConversionResultVC.message = data.message
                    ConversionResultVC.rate = String(data.rate)
                    
//                    self.clearAllTextFields()
                    
                    self.present(ConversionResultVC, animated: true)
                    
                case .failure(let error):
                    
                    print(error.localizedDescription)
                    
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
                                self.showAlert(title: "Something went wrong",mesage: "Please try again later...")
                            }
                        }
                    }
                
                else if let httpStatusCode = response.response?.statusCode{
                    print(httpStatusCode)
                    switch httpStatusCode{
                    case 400:
                        DispatchQueue.main.async {
                            self.showAlert(mesage: "Please type a valid amount!")
                        }
                    case 401:
                        DispatchQueue.main.async {
                            self.showAlert(mesage: "Unauthorized attempt, please try again")
                        }
                    case 404:
                        DispatchQueue.main.async {
                            self.showAlert(mesage: "Un-Supported Currency Code")
                        }
                    case 500..<599:
                        DispatchQueue.main.async {
                            self.showAlert(title: "Something went wrong",mesage: "Please try again later...")
                        }
                    default:
                        print(httpStatusCode)
                    }
                }
                    
                    
                }
                
                
            }
        }
        catch let error {
            print("error : ",error.localizedDescription)
            self.showAlert(title: "Something went wrong",mesage: "Please try again later...")
        }
        
    }
    
    
    func showAlert(title : String = "Alert",mesage : String = "no coin related information found!"){
        let alert = UIAlertController(title: title, message: mesage, preferredStyle: .alert)
    
        alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: {_ in
//            self.dismiss(animated: true)
        }))
    
        self.present(alert,animated: true)
    
    }
    
    
    // loading
    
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
    
    
    func clearAllTextFields(){
        self.fromAmountTextField.text = ""
        self.fromCurrencyDropDown.text = ""
        self.toCurrencyDropDown.text = ""
        self.fromCurrencyCode = ""
        self.toCurrencyCode = ""
    }
    
    
    
    // show pro vc
    
    func showProVC(){
        let ProViewController = self.storyboard?.instantiateViewController(withIdentifier: "ProViewController") as! ProViewController
        
        ProViewController.modalPresentationStyle = .fullScreen
        
        self.present(ProViewController, animated: true)
    }
    
    
    
    // handle keyboard
    
    @objc func donePressed(){
        view.endEditing(true)
    }
    
    
}

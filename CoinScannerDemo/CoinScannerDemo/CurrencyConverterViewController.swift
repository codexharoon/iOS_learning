//
//  CurrencyConverterViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 25/08/2025.
//

import UIKit
import iOSDropDown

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
    
    var fromCurrencyCode : String = ""
    var toCurrencyCode : String = ""
    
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
        let ConversionResultVC = self.storyboard?.instantiateViewController(withIdentifier: "ConversionResultViewController") as! ConversionResultViewController
        
        ConversionResultVC.modalPresentationStyle = .fullScreen
        
        self.present(ConversionResultVC, animated: true)
    }
    
    
}

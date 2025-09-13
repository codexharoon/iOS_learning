//
//  ProViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 28/08/2025.
//

import UIKit
import StoreKit
import SVProgressHUD

class ProViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    @IBOutlet weak var ContinueForFreeLabel: UILabel!
    
    @IBOutlet weak var plansCollectionView: UICollectionView!
    @IBOutlet weak var plansCollectionViewHeight: NSLayoutConstraint!
    
    @IBOutlet weak var continueBtn: UIButton!
    
    @IBOutlet weak var purchaseDescTextView: UITextView!
    @IBOutlet weak var termsBtn: UIButton!
    @IBOutlet weak var restoreBtn: UIButton!
    @IBOutlet weak var privacyBtn: UIButton!
    
    
    var plans = ["Weekly Plan", "Monthly Plan", "Yearly Plan", "LifeTime Plan"]
    var planType: [String] = ["Basic Plan", "3 Day Free Trial", "Standard Plan", "50% Off"]
    var planDetail: [String] = ["Per Day", "Per Week", "Per Month", ""]
    var productList = [weeklySub,monthSub,yearlySub,lifeTimeProduct]
    var amount = [4.99, 9.99, 29.99, 59.99]
    let offDays = [7, 4, 12, 1]
    var selectedProduct = 1
    var previousCell: ProPlansCollectionViewCell?
    var price: String?
    var planAmount: [Double] = []
    var attributeString: NSAttributedString?
    var freestring: NSAttributedString?
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        changeButton()
        findValues()
        
        
        // continue for free
        self.setupContinueForFreeLabelAction()
        
        
        // collection view
        self.plansCollectionView.delegate = self
        self.plansCollectionView.dataSource = self
        
        NotificationCenter.default.addObserver(self, selector: #selector(loadProduct(notifiaction: )), name: .loadProduct, object: nil)
        
        
        // buy btn
        
        self.continueBtn.layer.cornerRadius = 30
        self.continueBtn.layer.masksToBounds = true
        
        
        // bottom btns
        
        self.addUnderlineToBtn(btn: self.termsBtn)
        self.addUnderlineToBtn(btn: self.restoreBtn)
        self.addUnderlineToBtn(btn: self.privacyBtn)
        
    }
    
    
    
    // buy Plan Btn
    
    @IBAction func BuyBtn(_ sender: Any) {
        buyProduct(productId: productList[selectedProduct])
    }
    
    
    @IBAction func restorebtn(_ sender: Any) {
        SVProgressHUD.show(withStatus: "Please wait...")
        
        SwiftyStoreKit.restorePurchases { results in
            DispatchQueue.main.async {
                SVProgressHUD.dismiss()
                
                if results.restoredPurchases.count > 0 {
//                    If lifetime id found, make user pro
                    let filterLifeTimeIDs = results.restoredPurchases.filter { purchase in
                        lifeTimeProduct.contains(purchase.productId)
                    }
                    
                    if filterLifeTimeIDs.isEmpty {
                        userDefault.set(false, forKey: IS_LIFETIME_USER)
                    } else {
                        NotificationCenter.default.post(name: .purchaseCheck, object: nil)
                        self.dismiss(animated: true)
                        userDefault.set(true, forKey: IS_LIFETIME_USER)
                    }
                }
            }
        }
    }
    
    
    @IBAction func privacyPolicyBtn(_ sender: Any) {
        if let url = URL(string: privacyPolicyURL) {
            UIApplication.shared.open(url)
        }
    }
    
    @IBAction func termsBtn(_ sender: Any) {
        if let url = URL(string: termsNcondition) {
            UIApplication.shared.open(url)
        }
    }
    
    
    // continue for free
    
    func setupContinueForFreeLabelAction(){
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleContinueForFreeTap))
        
        self.ContinueForFreeLabel.isUserInteractionEnabled = true
        self.ContinueForFreeLabel.addGestureRecognizer(tap)
        
        
        
    }
    
    @objc func handleContinueForFreeTap(){
        self.closeProView()
    }
    
    
    func closeProView(){
        self.dismiss(animated: true)
    }
    
    
    
    // collection view
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return productList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "plancell", for: indexPath) as! ProPlansCollectionViewCell
        
        cell.priceBreakDownLabel.attributedText = nil
        
        cell.titleLabel.text = plans[indexPath.item]
        cell.subTitleLabel.text = planType[indexPath.item]
        
        if let prod = getSelectedPro(id: productList[indexPath.item]) {
            cell.priceLabel.text = prod.localizedPrice ?? ""
            cell.priceBreakDownLabel.attributedText = NSAttributedString(string: "")
            cell.priceBreakDownLabel.text = (prod.priceLocale.currencySymbol ?? "") + " " + String(format: "%.2f", self.setOffPrice(price: prod.price.doubleValue, days: offDays[indexPath.item])) + " " + planDetail[indexPath.item]
            if indexPath.item == 3 {
                let lifetimePrice = (prod.priceLocale.currencySymbol ?? "") + " " + String(format: "%.2f", (prod.price.doubleValue * 2))
                let attributeString = NSMutableAttributedString(string: lifetimePrice)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: NSUnderlineStyle.thick.rawValue, range: NSRange(location: 0, length: attributeString.length))
                attributeString.addAttribute(NSAttributedString.Key.strikethroughColor, value: UIColor.red, range: NSRange(location: 0, length: attributeString.length))
                cell.priceBreakDownLabel.attributedText = attributeString
            }
        } else {
            cell.priceLabel.text = "$" + String(amount[indexPath.item])
            cell.priceBreakDownLabel.attributedText = NSAttributedString(string: "")
            cell.priceBreakDownLabel.text = "$" + " " + String(format: "%.2f", self.setOffPrice(price: amount[indexPath.item], days: offDays[indexPath.item])) + " " + planDetail[indexPath.item]
            
            if indexPath.item == 3 {
                let lifetimePrice = "$ " + String(format: "%.2f", (amount[indexPath.item] * 2))
                let attributeString = NSMutableAttributedString(string: lifetimePrice)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: NSUnderlineStyle.thick.rawValue, range: NSRange(location: 0, length: attributeString.length))
                attributeString.addAttribute(NSAttributedString.Key.strikethroughColor, value: UIColor.red, range: NSRange(location: 0, length: attributeString.length))
                cell.priceBreakDownLabel.attributedText = attributeString
            }
        }
        
        if selectedProduct == indexPath.item {
            cell.cellView.layer.borderColor = #colorLiteral(red: 1, green: 0.7179999948, blue: 0.0120000001, alpha: 1)
            cell.cellView.layer.borderWidth = 2
            cell.titleLabel.textColor = #colorLiteral(red: 1, green: 0.7179999948, blue: 0.0120000001, alpha: 1)
        }
        else {
            cell.cellView.layer.borderColor = UIColor.clear.cgColor
            cell.cellView.layer.borderWidth = 0
            cell.titleLabel.textColor = UIColor.white
        }
        return cell
    }
    
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == plansCollectionView {
            continueBtn.isEnabled = true
            selectedProduct = indexPath.item
            var size = 0
            if UIDevice.current.userInterfaceIdiom == .phone{
                size = 18
            } else{
                size = 22
            }
            if indexPath.item == 1{
                changeButton()
            } else if indexPath.item == 0{
//                let str = NSAttributedString(string: "SUBSCRIBE", attributes: [NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: CGFloat(size))])
//                continueBtn.setAttributedTitle(str, for: .normal)
                changeButton()
            } else if indexPath.item == 2{
                let str = NSAttributedString(string: "SUBSCRIBE NOW", attributes: [NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: CGFloat(size))])
                continueBtn.setAttributedTitle(str, for: .normal)
            } else {
                let str = NSAttributedString(string: "CONTINUE", attributes: [NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: CGFloat(size))])
                continueBtn.setAttributedTitle(str, for: .normal)
            }
            plansCollectionView.reloadData()
        }
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let height = (collectionView.frame.height / 4) - 10
        
        return CGSize(width: (collectionView.frame.width) - 10, height: height)
    }
    
    
    
    // add underline to btn
    
    func addUnderlineToBtn(btn:UIButton){
        if let btnTitle = btn.title(for: .normal){
            btn.setAttributedTitle(
                NSAttributedString(string: btnTitle, attributes: [
                    .underlineStyle : NSUnderlineStyle.single.rawValue
                ]),
                for: .normal)
        }
    }
}


extension ProViewController{
    
    @objc func loadProduct(notifiaction:Notification){
        changeButton()
        plansCollectionView.reloadData()
    }
    
    func changeButton() {
        let isIpad = UIDevice.current.userInterfaceIdiom == .pad
        let titleFontSize: CGFloat = isIpad ? 28: /*20*/18
        let subTextFontSize: CGFloat = isIpad ? 22 : 14
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        
        if let prod = getSelectedPro(id: productList[selectedProduct]) {
            let amount = prod.localizedPrice ?? ""
            continueBtn.setTitle("", for: .normal)
            
            let str = NSMutableAttributedString()
            let attributeString = NSAttributedString(string: "Try Free For 3 Days", attributes: [
                NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: titleFontSize),
                NSAttributedString.Key.foregroundColor: #colorLiteral(red: 0.00800000038, green: 0.1879999936, blue: 0.2779999971, alpha: 1),
                NSAttributedString.Key.paragraphStyle: paragraphStyle
            ])
            let newLineStr = NSAttributedString(string: "\n")
            let freestring = NSAttributedString(
                string: "then \(amount) per \(selectedProduct == 0 ? "week" : "month")", attributes: [
                NSAttributedString.Key.font: UIFont.systemFont(ofSize: subTextFontSize),
                NSAttributedString.Key.foregroundColor: #colorLiteral(red: 0.00800000038, green: 0.1879999936, blue: 0.2779999971, alpha: 1),
                NSAttributedString.Key.paragraphStyle: paragraphStyle
            ])
            str.append(attributeString)
            str.append(newLineStr)
            str.append(freestring)
            continueBtn.setAttributedTitle(str, for: .normal)
        } else {
            continueBtn.setTitle("", for: .normal)
            
            let str = NSMutableAttributedString()
            let attributeString = NSAttributedString(string: "Try Free For 3 Days", attributes: [
                NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: titleFontSize),
                NSAttributedString.Key.foregroundColor: #colorLiteral(red: 0.00800000038, green: 0.1879999936, blue: 0.2779999971, alpha: 1),
                NSAttributedString.Key.paragraphStyle: paragraphStyle
            ])
            // attributeString.addAttribute(.font, value: UIFont.systemFont(ofSize: 24))
            let newLineStr = NSAttributedString(string: "\n")
            let freestring = NSAttributedString(
                string: "then \(self.amount[selectedProduct]) per \(selectedProduct == 0 ? "week" : "month")", attributes: [
                NSAttributedString.Key.font: UIFont.systemFont(ofSize: subTextFontSize),
                NSAttributedString.Key.foregroundColor: #colorLiteral(red: 0.00800000038, green: 0.1879999936, blue: 0.2779999971, alpha: 1),
                NSAttributedString.Key.paragraphStyle: paragraphStyle
            ])
            str.append(attributeString)
            str.append(newLineStr)
            str.append(freestring)
            continueBtn.setAttributedTitle(str, for: .normal)
        }
    }
    
    func findValues() {
        let oneweek = 7
        let oneMonth = 4
        let oneYear = 12
        
        let oneWeekValue = amount[0] / Double(oneweek)
        let roundoneWeekValue = round(100*oneWeekValue)/100
        planAmount.append(roundoneWeekValue)
        
        let oneMonthValue = amount[1] / Double(oneMonth)
        
        let roundoneMonthValue = round(100*oneMonthValue)/100
        
        let oneYearValue = amount[2] / Double(oneYear)
        let roundoneYearValue = round(100*oneYearValue)/100
        
        planAmount.append(roundoneYearValue)
    }
    
    func setOffPrice(price: Double, days: Int) -> Double {
        let oneYearValue = price / Double(days)
        return oneYearValue
    }
    
    func buyProduct(productId: String) -> Void {
        SVProgressHUD.show(withStatus: "Please wait...")
        
        guard let product = getSelectedPro(id: productId) else {
            print("Product not found")
            SVProgressHUD.dismiss()
            return
        }
        
        SwiftyStoreKit.purchaseProduct(product, quantity: 1, atomically: true) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(_):
                DispatchQueue.main.async {
                    SVProgressHUD.dismiss()
                    if productId == lifeTimeProduct {
                        userDefault.set(true, forKey: IS_LIFETIME_USER)
                    } else {
                        userDefault.set(true, forKey: IS_SUBSCRIBED_USER)
                    }
                    NotificationCenter.default.post(name: .purchaseCheck, object: nil)
                    self.dismiss(animated: true, completion: nil)
                }
            case .error(_):
                SVProgressHUD.dismiss()
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .purchaseCheck, object: nil)
                }
            case .restored(_):
                return
            }
        }
    }
    
    func getSelectedPro(id:String)->SKProduct? {
        if let products = appDelegate.products {
            for product in products{
                if product.productIdentifier == id{
                    return product
                }
            }
        }
        return nil
    }
}

//
//  Constant.swift
//  CoinScannerDemo
//
//  Created by haroon on 29/08/2025.
//

import StoreKit

let appDelegate  = UIApplication.shared.delegate as! AppDelegate
let weeklySub = ""
let monthSub = ""
let yearlySub = ""
let appId = ""
let lifeTimeProduct = ""
let userDefault = UserDefaults.standard

let IS_LIFETIME_USER = "LIFETIME_USER"
let IS_SUBSCRIBED_USER = "SUBSCRIBED_USER"

//let userDefaults = UserDefaults.standard
let privacyPolicyURL = "https://www.tstechnology.org/privacy.html"
let termsNcondition = "https://www.tstechnology.org/Term&con.html"
let contactusURL = "https://www.tstechnology.org/contect-us.html"

let appstorePurchaseDesc = """
   Payment will be charged to your iTunes account at confirmation of purchase. Your subscription will automatically renew unless auto-renew is turned off at least 24-hours before the end of the current subscription period. Your account will be charged for renewal within 24-hours prior to the end of the current subscription period. Automatic renewals will cost the same price you were originally charged for the subscription.You can manage your subscriptions and turn off auto-renewal by going to your Account Settings on the App Store after purchase. Read our terms of service and Privacy Policy for more information. 
"""


func isPremiumUser() -> Bool {
    if userDefault.bool(forKey: IS_LIFETIME_USER) == true {
        return true
    }
    if userDefault.bool(forKey: IS_SUBSCRIBED_USER) == true {
        return true
    }
    return true
}


func rateApp() {
    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
        if #available(iOS 14.0, *) {
            SKStoreReviewController.requestReview(in: scene)
        } else {
            showRatingPromptIfNeeded()
        }
    }
}
 
func showRatingPromptIfNeeded() {
    let alert = UIAlertController(title: "Rate This App", message: "Enjoying the app? Please take a moment to rate it.", preferredStyle: .alert)
    let rateAction = UIAlertAction(title: "Rate", style: .default) { (_) in
        if let url = URL(string: "itms-apps://itunes.apple.com/app/" + appId + "?action=write-review") {
            UIApplication.shared.open(url)
        }
    }
    let cancelAction = UIAlertAction(title: "Not Now", style: .cancel) { (_) in
        
    }
    alert.addAction(rateAction)
    alert.addAction(cancelAction)
}


extension Notification.Name {
    static let loadProduct = Notification.Name("loadProduct")
    static let purchaseCheck = Notification.Name("purchaseCheck")
    static let  buySubscription = Notification.Name("buySubscription")
    static let coinScanner = Notification.Name("CoinScanner")
}


struct UserDefKeys{
    static let currencyConvertCount = "currencyConvertCount"
    static let coinScanCount = "coinScanCount"
}

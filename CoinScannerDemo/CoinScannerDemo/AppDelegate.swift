//
//  AppDelegate.swift
//  CoinScannerDemo
//
//  Created by haroon on 09/08/2025.
//

import UIKit
import CoreData
import StoreKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {


    var products:[SKProduct]? = []

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        loadProducts()
        getPurchases()
        if userDefault.bool(forKey : IS_SUBSCRIBED_USER){
            verifyReceipt()
        }
        return true
    }
    

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }

    
}

extension AppDelegate{
    
    func getPurchases()-> Void{
        SwiftyStoreKit.shouldAddStorePaymentHandler = { payment , product in
            return true
        }
        SwiftyStoreKit.completeTransactions(atomically: true) { purchases in
        }
    }
    
    func loadProducts(){
        SwiftyStoreKit.retrieveProductsInfo([weeklySub,monthSub,yearlySub,lifeTimeProduct]) { (results) in
            if results.retrievedProducts.count > 0 {
                //print(results.retrievedProducts)
                self.products = Array(results.retrievedProducts)
            }
            NotificationCenter.default.post(name: .loadProduct, object: nil)
        }
    }
    
    func verifyReceipt() -> Void{
        
        let appleValidator = AppleReceiptValidator(service: .production , sharedSecret: "")
        SwiftyStoreKit.verifyReceipt(using: appleValidator, forceRefresh: true) {(result) in
            switch result {
            case .success(let receipt):
                let productIds = Set([weeklySub,monthSub,yearlySub,lifeTimeProduct])
                let purchaseResult = SwiftyStoreKit.verifySubscriptions(productIds: productIds, inReceipt: receipt)
                switch purchaseResult {
                case .purchased( _ , _):
                    userDefault.set(true, forKey: IS_SUBSCRIBED_USER)
                    NotificationCenter.default.post(name: .purchaseCheck, object: nil)
                case .expired( _, _):
                    NotificationCenter.default.post(name: .purchaseCheck, object: nil)
                    break
                case .notPurchased:
                    NotificationCenter.default.post(name: .purchaseCheck, object: nil)
                    break
                case .billingRetry( _, _):
                    userDefault.set(true, forKey: IS_SUBSCRIBED_USER)
                    NotificationCenter.default.post(name: .purchaseCheck, object: nil)
                    break
                }
            case .error(_):
                break
            case .cancelError(error: _):
                break
            }
            
        }
    }
}

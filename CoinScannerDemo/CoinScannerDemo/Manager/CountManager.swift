//
//  CountManager.swift
//  CoinScannerDemo
//
//  Created by haroon on 04/09/2025.
//

import Foundation


class CountManager{
    
    static let shared = CountManager()
    
    private enum Keys {
        static let coinScanCount = "cointScanCount"
        static let currencyConvertCount = "currencyConvertCount"
    }
    
    private let coinScanTrailLimit : Int = 2
    private let currencyConvertTrailLimit : Int = 2
    
    var coinScanCount : Int {
        UserDefaults.standard.integer(forKey: Keys.coinScanCount)
    }
    
    var currencyConvertCount : Int {
        UserDefaults.standard.integer(forKey: Keys.currencyConvertCount)
    }
    
    
    // coin scan
    
    func incrementCoinScanCount() {
        UserDefaults.standard.set(self.coinScanCount + 1, forKey: Keys.coinScanCount)
    }
    
    
    func resetCoinScanCount(){
        UserDefaults.standard.set(0, forKey: Keys.coinScanCount)
    }
    
    func hasCoinScanFreeTrailRemaining() -> Bool {
        return self.coinScanCount < self.coinScanTrailLimit
    }
    
    
    
    // currency converter
    
    func incrementCurrencyConvertCount() {
        UserDefaults.standard.set(self.currencyConvertCount + 1, forKey: Keys.currencyConvertCount)
    }
    
    
    func resetCurrencyConvertCount(){
        UserDefaults.standard.set(0, forKey: Keys.currencyConvertCount)
    }
    
    
    func hasCurrencyConvertFreeTrailRemaining() -> Bool {
        return self.currencyConvertCount < self.currencyConvertTrailLimit
    }
}

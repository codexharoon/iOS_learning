//
//  CurrencyConverterModel.swift
//  CoinScannerDemo
//
//  Created by haroon on 26/08/2025.
//

import Foundation


struct CurrencyConverterModel : Codable{
    let from : String
    let to : String
    let amount : Double
}


struct CurrencyConverterResponse: Codable {
    let message : String
    let rate : Double
}

//
//  ExploreCoin.swift
//  CoinScannerDemo
//
//  Created by haroon on 27/08/2025.
//

import Foundation

struct CoinData: Codable {
    let coins: [Coin]
}

struct Coin: Codable {
    let title: String
    let subtitle: String
    let description: String
    let image: String
    let isFree : Bool
}

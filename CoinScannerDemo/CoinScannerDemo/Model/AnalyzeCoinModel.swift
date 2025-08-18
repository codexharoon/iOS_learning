//
//  AnalyzeCoinModel.swift
//  CoinScannerDemo
//
//  Created by haroon on 16/08/2025.
//

import Foundation

struct AnalyzeCoinModel: Codable {
    let success: Bool
    let analysis: Analysis
    let timestamp: String

    enum CodingKeys: String, CodingKey {
        case success
        case analysis
        case timestamp
    }
}

struct Analysis: Codable {
    let country: String
    let yearOfIssue: String
    let coinType: String
    let edgeType: String
    let alignment: String
    let diameter: String
    let obverse: Obverse
    let reverse: Reverse
    let history: String

    enum CodingKeys: String, CodingKey {
        case country
        case yearOfIssue = "year_of_issue"
        case coinType = "coin_type"
        case edgeType = "edge_type"
        case alignment
        case diameter
        case obverse
        case reverse
        case history
    }
}

struct Obverse: Codable {
    let inscription: String
    let yearOfMinting: String

    enum CodingKeys: String, CodingKey {
        case inscription
        case yearOfMinting = "year_of_minting"
    }
}

struct Reverse: Codable {
    let monogram: String
    let calligraphy: String

    enum CodingKeys: String, CodingKey {
        case monogram = "Monogram"    // note: capital M in JSON
        case calligraphy
    }
}


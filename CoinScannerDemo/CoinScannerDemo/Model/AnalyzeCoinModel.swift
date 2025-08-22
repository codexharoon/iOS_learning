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
    
    
    static func dummy() -> AnalyzeCoinModel {
            return AnalyzeCoinModel(
                success: true,
                analysis: Analysis(
                    country: "Pakistan",
                    yearOfIssue: "2005",
                    coinType: "Commemorative",
                    edgeType: "Reeded",
                    alignment: "Coin Alignment",
                    diameter: "24.5 mm",
                    obverse: Obverse(
                        inscription: "State Bank of Pakistan",
                        yearOfMinting: "2005"
                    ),
                    reverse: Reverse(
                        monogram: "Pentagon with numeral '5'",
                        calligraphy: "Islamic Calligraphy around edge"
                    ),
                    history: "The 5 Rupee (2015) coin was issued to facilitate everyday transactions. Made of copper-nickel, it featured the crescent and star with 'Islami Jamhuria Pakistan' on the obverse and a pentagon with the numeral '5' on the reverse. With a weight of 3.0 grams and a diameter of 18.5 mm, it was a standard circulating coin. The reeded edge and round shape added to its unique design. This coin remains historically and numismatically valuable for collectors."
                ),
                timestamp: "2025-08-16T12:34:56Z"
            )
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


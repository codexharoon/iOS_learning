//
//  AnalyzeCoinFailureModel.swift
//  CoinScannerDemo
//
//  Created by haroon on 18/08/2025.
//

import Foundation


struct AnalyzeCoinFailureModel : Codable {
    let success : Bool
    let analysis : FailureAnalysis
    let timestamp : String
    
    
    enum CodingKeys : String , CodingKey {
        case success
        case analysis
        case timestamp
    }
}


struct FailureAnalysis : Codable{
    let error : String
    let rawResponse : String
    
    
    enum CodingKeys : String , CodingKey {
        case error
        case rawResponse = "raw_response"
    }
}

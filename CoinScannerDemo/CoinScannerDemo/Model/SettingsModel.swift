//
//  SettingsModel.swift
//  CoinScannerDemo
//
//  Created by haroon on 02/09/2025.
//

import Foundation


struct SettingsModel {
    let imgName : String
    let title : String
    
    
    
    
    static func getSettingsData() -> [SettingsModel] {
        return [
            SettingsModel(imgName: "share", title: "Share App"),
            SettingsModel(imgName: "privacy", title: "Privacy Policy"),
            SettingsModel(imgName: "contact", title: "Contact us"),
            SettingsModel(imgName: "terms", title: "Terms & Conditions"),
        ]
    }
}

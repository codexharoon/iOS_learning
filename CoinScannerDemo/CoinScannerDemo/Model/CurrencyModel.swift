//
//  CurrencyModel.swift
//  CoinScannerDemo
//
//  Created by haroon on 25/08/2025.
//

import Foundation


import Foundation

// Root Model
struct CountriesResponse: Codable {
    let countries: Countries
}

// Countries object
struct Countries: Codable {
    let country: [Country]
}

// Country object
struct Country: Codable {
    let countryCode: String
    let countryName: String
    let currencyCode: String
    let population: String
    let capital: String
    let continentName: String
}


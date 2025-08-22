//
//  AnalyzeCoinDataModel.swift
//  CoinScannerDemo
//
//  Created by haroon on 20/08/2025.
//

import Foundation

struct MainSectionModel{
    let title : String
    let subSections : [SubSectionModel]
}


struct SubSectionModel{
    let title : String
    let items : [RowModel]
}


struct RowModel{
    let key: String
    let value : String
}



func mapToAnalyzeCoinDataModel(from coinData : AnalyzeCoinModel) -> [MainSectionModel]{
    let analysis = coinData.analysis
    
    return [
        MainSectionModel(
            title: analysis.country,
            subSections: [
                SubSectionModel(title: "Information", items: [
                    RowModel(key: "Country", value: analysis.country),
                    RowModel(key: "Year of Issue", value: analysis.yearOfIssue),
                    RowModel(key: "Coin Type", value: analysis.coinType),
                    RowModel(key: "Edge Type", value: analysis.edgeType),
                    RowModel(key: "Alignment", value: analysis.alignment),
                    RowModel(key: "Diameter", value: analysis.diameter)
                ])
        ]),
        
        MainSectionModel(title: "Coin Info", subSections: [
            SubSectionModel(
                title: "Obverse",
                items: [
                    RowModel(key: "Inscription", value: analysis.obverse.inscription),
                    RowModel(key: "Year of Minting", value: analysis.obverse.yearOfMinting)
                ]
            ),
            SubSectionModel(
                title: "Reverse",
                items: [
                    RowModel(key: "Monogram", value: analysis.reverse.monogram),
                    RowModel(key: "Calligraphy", value: analysis.reverse.calligraphy)
                ]
            ),
            SubSectionModel(
                title: "History",
                items: [
                    RowModel(key: "Description", value: analysis.history)
                ]
            )
            
        ])
    ]
}



func mapCoinDataToInfoRowModel(coinData : AnalyzeCoinModel) -> [RowModel]{
    let analysis = coinData.analysis
    
    return [
        RowModel(key: "Country:", value: analysis.country),
        RowModel(key: "Year of Issue:", value: analysis.yearOfIssue),
        RowModel(key: "Coin Type:", value: analysis.coinType),
        RowModel(key: "Edge Type:", value: analysis.edgeType),
        RowModel(key: "Alignment:", value: analysis.alignment),
        RowModel(key: "Diameter:", value: analysis.diameter)
    ]
}

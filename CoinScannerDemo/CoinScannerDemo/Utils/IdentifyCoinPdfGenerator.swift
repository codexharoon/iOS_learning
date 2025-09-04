//
//  IdentifyCoinPdfGenerator.swift
//  CoinScannerDemo
//
//  Created by haroon on 04/09/2025.
//

import Foundation
import PDFKit


class IdentifyCoinPdfGenerator{
    
    static func createCoinPdf(image : UIImage? , coinData : AnalyzeCoinModel) -> Data{
        let format = UIGraphicsPDFRendererFormat()
        
        let pageWidth: CGFloat = 1000
        let pageHeight: CGFloat = 1414
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            var yOffset : CGFloat = 20
                        
            if let img = image {
                let targetWidth: CGFloat = 600   // your fixed width
                let targetHeight: CGFloat = 300  // your fixed height
                
                // Center horizontally, keep at top with yOffset
                let x = (pageRect.width - targetWidth) / 2
                let rect = CGRect(x: x, y: yOffset, width: targetWidth, height: targetHeight)
                
                img.draw(in: rect)
                yOffset += targetHeight + 20
            }
            
            
            
            // Text attributes
            
            let titleAttrs : [NSAttributedString.Key : Any]  = [
                .font : UIFont.boldSystemFont(ofSize: 20),
                .foregroundColor : UIColor.black
            ]
            
            let keyAttrs : [NSAttributedString.Key : Any] = [
                .font : UIFont.boldSystemFont(ofSize: 14),
                .foregroundColor : UIColor.black
            ]
            
            let valueAttrs : [NSAttributedString.Key : Any] = [
                .font : UIFont.systemFont(ofSize: 14),
                .foregroundColor : UIColor.darkGray
            ]
            
            
            func drawText(_ text: String, attrs: [NSAttributedString.Key: Any], spacing: CGFloat = 8) {
                            let attributed = NSAttributedString(string: text, attributes: attrs)
                            let rect = CGRect(x: 20, y: yOffset, width: pageRect.width - 40, height: .greatestFiniteMagnitude)
                            let size = attributed.boundingRect(with: rect.size, options: .usesLineFragmentOrigin, context: nil).size
                            attributed.draw(in: CGRect(x: 20, y: yOffset, width: rect.width, height: size.height))
                            yOffset += size.height + spacing
            }
                        
            // Title
            drawText("Coin Information", attrs: titleAttrs, spacing: 20)
            
            // Details
            let analysis = coinData.analysis
            
            drawText("Country:", attrs: keyAttrs, spacing: 2)
            drawText(analysis.country, attrs: valueAttrs)
            
            drawText("Year of Issue:", attrs: keyAttrs, spacing: 2)
            drawText(analysis.yearOfIssue, attrs: valueAttrs)
            
            drawText("Coin Type:", attrs: keyAttrs, spacing: 2)
            drawText(analysis.coinType, attrs: valueAttrs)
            
            drawText("Edge Type:", attrs: keyAttrs, spacing: 2)
            drawText(analysis.edgeType, attrs: valueAttrs)
            
            drawText("Alignment:", attrs: keyAttrs, spacing: 2)
            drawText(analysis.alignment, attrs: valueAttrs)
            
            drawText("Diameter:", attrs: keyAttrs, spacing: 2)
            drawText(analysis.diameter, attrs: valueAttrs)
            
            drawText("Obverse:", attrs: titleAttrs, spacing: 5)
            drawText("Inscription: \(analysis.obverse.inscription)", attrs: valueAttrs)
            drawText("Year of Minting: \(analysis.obverse.yearOfMinting)", attrs: valueAttrs)
            
            drawText("Reverse:", attrs: titleAttrs, spacing: 5)
            drawText("Monogram: \(analysis.reverse.monogram)", attrs: valueAttrs)
            drawText("Calligraphy: \(analysis.reverse.calligraphy)", attrs: valueAttrs)
            
            drawText("History:", attrs: titleAttrs, spacing: 5)
            drawText(analysis.history, attrs: valueAttrs, spacing: 10)
            
        }
        
        return data
        
    }
    
}

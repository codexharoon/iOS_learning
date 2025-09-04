//
//  CoinCollectionCollectionViewCell.swift
//  CoinScannerDemo
//
//  Created by haroon on 03/09/2025.
//

import UIKit

class CoinCollectionCollectionViewCell: UICollectionViewCell {
    
    
    @IBOutlet weak var cellView: UIView!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var cellDataView: UIView!
    
    @IBOutlet weak var countryLabel: UILabel!
    @IBOutlet weak var yearPlusEdgeLabel: UILabel!
    
    @IBOutlet weak var nextBtn: UIButton!
    @IBOutlet weak var collectedBtn: UIButton!
    
    
    override func awakeFromNib() {
        self.layer.cornerRadius = 25
        self.cellView.layer.cornerRadius = 25
        self.cellDataView.layer.cornerRadius = 25
        
        self.nextBtn.isUserInteractionEnabled = false
        self.collectedBtn.isUserInteractionEnabled = false
    }
    
    
    
}

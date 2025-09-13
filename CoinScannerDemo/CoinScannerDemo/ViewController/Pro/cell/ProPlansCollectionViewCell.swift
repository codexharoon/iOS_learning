//
//  ProPlansCollectionViewCell.swift
//  CoinScannerDemo
//
//  Created by haroon on 28/08/2025.
//

import UIKit

class ProPlansCollectionViewCell: UICollectionViewCell {
    
    
    @IBOutlet weak var cellView: UIView!
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var priceBreakDownLabel: UILabel!
    
    
    
    override func awakeFromNib() {
        self.cellView.layer.cornerRadius = 25
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        priceBreakDownLabel.attributedText = nil
    }
    
}

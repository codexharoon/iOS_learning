//
//  SettingsCollectionViewCell.swift
//  CoinScannerDemo
//
//  Created by haroon on 01/09/2025.
//

import UIKit

class SettingsCollectionViewCell: UICollectionViewCell {
    
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var cellView: UIView!
    
    
    override func awakeFromNib() {
        self.cellView.layer.cornerRadius = 25
    }
}

//
//  ExploreCoinCollectionViewCell.swift
//  CoinScannerDemo
//
//  Created by haroon on 27/08/2025.
//

import UIKit

protocol ExploreCoinCollectionViewCellDelegate: AnyObject {
    func didTapCoinInfoButton(for cell: ExploreCoinCollectionViewCell)
}

class ExploreCoinCollectionViewCell: UICollectionViewCell {
    
    var delegate : ExploreCoinCollectionViewCellDelegate?
    
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var subTitleLabel: UILabel!
    
    @IBOutlet weak var coinInfoBtn: UIButton!
    
    @IBOutlet weak var coinImageView: UIImageView!
    
    
    @IBOutlet weak var cellView: UIView!
    
    
    override func awakeFromNib() {
        
        cellView.layer.cornerRadius = 25
        cellView.layer.masksToBounds = true
    }
    
    @IBAction func coinInfoBtnAction(_ sender: UIButton) {
        self.delegate?.didTapCoinInfoButton(for: self)
    }
    
}

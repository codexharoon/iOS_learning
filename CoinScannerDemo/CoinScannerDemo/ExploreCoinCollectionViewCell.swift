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
    
    
    override func awakeFromNib() {
        coinImageView.layer.cornerRadius = 10
    }
    
    @IBAction func coinInfoBtnAction(_ sender: UIButton) {
        self.delegate?.didTapCoinInfoButton(for: self)
    }
    
}

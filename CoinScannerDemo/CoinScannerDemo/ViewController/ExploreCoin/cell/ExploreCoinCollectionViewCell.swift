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
    
    var delegate : ExploreCoinCollectionViewCellDelegate!
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var coinInfoBtn: UIButton!
    @IBOutlet weak var coinImageView: UIImageView!
    
    
    @IBOutlet weak var ProImage: UIImageView!
    @IBOutlet weak var cellView: UIView!
    let gradientLayer = CAGradientLayer()
    
    
    override func awakeFromNib() {
        
        gradientLayer.colors = [
            #colorLiteral(red: 0.6117647059, green: 0.1215686275, blue: 0.2196078431, alpha: 1).cgColor,
            #colorLiteral(red: 0.01568627451, green: 0.0431372549, blue: 0.05490196078, alpha: 1).cgColor
        ]
        
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        
        cellView.layer.insertSublayer(gradientLayer, at: 0)
        
        cellView.layer.cornerRadius = 25
        cellView.layer.masksToBounds = true
    }
    
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = self.bounds
        
    }
    
    
    @IBAction func coinInfoBtnAction(_ sender: UIButton) {
        self.delegate.didTapCoinInfoButton(for: self)
    }
    
}

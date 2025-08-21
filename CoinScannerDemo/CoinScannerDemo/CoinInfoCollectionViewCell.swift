//
//  CoinInfoCollectionViewCell.swift
//  CoinScannerDemo
//
//  Created by haroon on 21/08/2025.
//

import UIKit

class CoinInfoCollectionViewCell: UICollectionViewCell, UICollectionViewDataSource, UICollectionViewDelegate,UICollectionViewDelegateFlowLayout {
    
    @IBOutlet weak var mainSectionLabel: UILabel!
    
    @IBOutlet weak var mainSectionCollectionView: UICollectionView!
    
    var subSections : [SubSectionModel] = []
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        mainSectionCollectionView.delegate = self
        mainSectionCollectionView.dataSource = self
    }
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        self.subSections.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "scell", for: indexPath) as! SubSectionCollectionViewCell
        
        let data = self.subSections[indexPath.row]
        
        cell.subSectionLabel.text = data.title
        cell.keyValueData = data.items
        
        cell.subSectionCollectionView.reloadData()
        
        return cell
    }
    
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//        return CGSize(width: 353, height: 100)
//    }

    
}

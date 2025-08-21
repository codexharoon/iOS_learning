//
//  SubSectionCollectionViewCell.swift
//  CoinScannerDemo
//
//  Created by haroon on 21/08/2025.
//

import UIKit

class SubSectionCollectionViewCell: UICollectionViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    
    @IBOutlet weak var subSectionLabel: UILabel!
    
    @IBOutlet weak var subSectionCollectionView: UICollectionView!
    
    var keyValueData : [RowModel] = []
    
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.subSectionCollectionView.delegate = self
        self.subSectionCollectionView.dataSource = self
    }
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        self.keyValueData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "kvcell", for: indexPath) as! KeyValueCollectionViewCell
        
        let data = self.keyValueData[indexPath.row]
        
        cell.keyLabel.text = data.key
        cell.valueLabel.text = data.value
        
        return cell
    }
    
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//        return CGSize(width: 321, height: 50)
//    }
    
}

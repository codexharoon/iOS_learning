//
//  EducationCell.swift
//  CVMaker
//
//  Created by haroon on 05/08/2025.
//

import UIKit

class EducationCell: UICollectionViewCell {
    
    
    @IBOutlet weak var yearDataLabel: UILabel!
    @IBOutlet weak var uniDataLabel: UILabel!
    @IBOutlet weak var fieldDataLabel: UILabel!
    @IBOutlet weak var gradeDataLabel: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    func setData(edu : Education){
        self.yearDataLabel.text = edu.year
        self.uniDataLabel.text = edu.institute
        self.fieldDataLabel.text = edu.field
        self.gradeDataLabel.text = edu.grade
    }

}

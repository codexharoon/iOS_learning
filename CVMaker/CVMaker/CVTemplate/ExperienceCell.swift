//
//  ExperienceCell.swift
//  CVMaker
//
//  Created by haroon on 05/08/2025.
//

import UIKit

class ExperienceCell: UICollectionViewCell {
    
    
    @IBOutlet weak var periodDataLabel: UILabel!
    @IBOutlet weak var companyNameDataLabel: UILabel!
    @IBOutlet weak var jobTitleDataLabel: UILabel!
    @IBOutlet weak var cityDataLabel: UILabel!
    @IBOutlet weak var descriptionDataLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    func setData(exp : Experience){
        let fullPeriod = exp.startPeriod + " - " + exp.endPeriod
        self.periodDataLabel.text = fullPeriod
        
        self.companyNameDataLabel.text = exp.companyName
        self.jobTitleDataLabel.text = exp.jobTitle
        self.cityDataLabel.text = exp.city
        self.descriptionDataLabel.text = exp.description
    }

}

//
//  ExperienceInfoTableViewCell.swift
//  CVMaker
//
//  Created by haroon on 02/08/2025.
//

import UIKit

protocol ExperienceInfoTableViewCellDelegate: AnyObject {
    func deleteExperienceInfo(at cell : ExperienceInfoTableViewCell)
}

class ExperienceInfoTableViewCell: UITableViewCell {
    var delegate : ExperienceInfoTableViewCellDelegate?
    
    @IBOutlet weak var jobTitleLabel: UILabel!
    
    @IBOutlet weak var companyNameLabel: UILabel!
    
    @IBOutlet weak var cityLabel: UILabel!
    
    @IBOutlet weak var DescriptionLabel: UILabel!
    
    @IBOutlet weak var startPeriodLabel: UILabel!
    
    @IBOutlet weak var endPeriodLabel: UILabel!
    
    @IBOutlet weak var deleteBtn: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
    @IBAction func deleteBtnAction(_ sender: Any) {
        self.delegate?.deleteExperienceInfo(at: self)
    }
    

}

//
//  EducationalInfoTableViewCell.swift
//  CVMaker
//
//  Created by haroon on 02/08/2025.
//

import UIKit

protocol EducationalInfoTableViewCellDelegate: AnyObject {
    func deleteEducationalInfo(at cell : EducationalInfoTableViewCell )
}

class EducationalInfoTableViewCell: UITableViewCell {
    
    var delegate: EducationalInfoTableViewCellDelegate?
    
    @IBOutlet weak var fieldLabel: UILabel!
    
    @IBOutlet weak var instituteLabel: UILabel!
    
    @IBOutlet weak var gradeLabel: UILabel!
    
    @IBOutlet weak var yearLabel: UILabel!
    
    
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
        self.delegate?.deleteEducationalInfo(at: self)
    }
    

}

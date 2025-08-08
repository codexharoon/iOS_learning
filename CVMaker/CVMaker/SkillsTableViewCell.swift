//
//  SkillsTableViewCell.swift
//  CVMaker
//
//  Created by haroon on 08/08/2025.
//

import UIKit

protocol SkillsTableViewCellDelegate: AnyObject {
    func didTapDeleteSkillBtn(at cell : SkillsTableViewCell)
}

class SkillsTableViewCell: UITableViewCell {
    var delegate : SkillsTableViewCellDelegate?
    
    @IBOutlet weak var skillNameLabel: UILabel!
    
    @IBOutlet weak var deleteSkillBtn: UIButton!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    @IBAction func deleteSkillBtnAction(_ sender: Any) {
        self.delegate?.didTapDeleteSkillBtn(at: self)
    }

}

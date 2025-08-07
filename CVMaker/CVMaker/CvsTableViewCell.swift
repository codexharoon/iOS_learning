//
//  CvsTableViewCell.swift
//  CVMaker
//
//  Created by haroon on 07/08/2025.
//

import UIKit

protocol CvsTableViewCellDelegate: AnyObject {
    func didTapOpenFileBtn(at cell : CvsTableViewCell)
    func didTapShareFileBtn(at cell : CvsTableViewCell)
    func didTapDeleteFileBtn(at cell : CvsTableViewCell)
}

class CvsTableViewCell: UITableViewCell {
    var delegate : CvsTableViewCellDelegate?
    
    @IBOutlet weak var fileImg: UIImageView!
    
    @IBOutlet weak var filename: UILabel!
    
    @IBOutlet weak var openFileBtn: UIButton!
    
    @IBOutlet weak var shareFileBtn: UIButton!
    
    @IBOutlet weak var deleteFileBtn: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
    @IBAction func openFileBtnAction(_ sender: Any) {
        self.delegate?.didTapOpenFileBtn(at: self)
    }
    
    
    @IBAction func shareFileBtnAction(_ sender: Any) {
        self.delegate?.didTapShareFileBtn(at: self)
    }
    
    
    @IBAction func deleteFileBtnAction(_ sender: Any) {
        self.delegate?.didTapDeleteFileBtn(at: self)
    }
    
}

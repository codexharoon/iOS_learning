//
//  FilesTableViewCell.swift
//  ImageScannertoTextPdf
//
//  Created by haroon on 28/07/2025.
//

import UIKit

protocol FilesTableViewCellDelegate:AnyObject {
    func didTapOpen(at cell : FilesTableViewCell)
    func didTapShare(at cell : FilesTableViewCell)
    func didTapDelete(at cell : FilesTableViewCell)
}

class FilesTableViewCell: UITableViewCell {
    var delegate : FilesTableViewCellDelegate?
    
    @IBOutlet weak var docImage: UIImageView!
    
    @IBOutlet weak var docName: UILabel!
    
    @IBOutlet weak var openFileBtn: UIButton!
    
    @IBOutlet weak var shareFileBtn: UIButton!
    
    @IBOutlet weak var DeleteFileBtn: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
    @IBAction func openFileBtnAction(_ sender: Any) {
        self.delegate?.didTapOpen(at: self)
    }
    
    
    @IBAction func shareFileBtnAction(_ sender: Any) {
        self.delegate?.didTapShare(at: self)
    }
    
    
    @IBAction func deleteFileBtnAction(_ sender: Any) {
        self.delegate?.didTapDelete(at: self)
    }
    
}

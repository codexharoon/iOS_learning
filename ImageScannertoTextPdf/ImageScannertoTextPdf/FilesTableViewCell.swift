//
//  FilesTableViewCell.swift
//  ImageScannertoTextPdf
//
//  Created by haroon on 28/07/2025.
//

import UIKit

class FilesTableViewCell: UITableViewCell {

    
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
    }
    
    
    @IBAction func shareFileBtnAction(_ sender: Any) {
    }
    
    
    @IBAction func deleteFileBtnAction(_ sender: Any) {
    }
    
}

//
//  ExperienceInfoViewController.swift
//  CVMaker
//
//  Created by haroon on 02/08/2025.
//

import UIKit

class ExperienceInfoViewController: UIViewController,ExperienceInfoTableViewCellDelegate {


    @IBOutlet weak var compNameTextField: UITextField!
    
    @IBOutlet weak var jobTitleTextField: UITextField!

    @IBOutlet weak var cityTextField: UITextField!
        
    @IBOutlet weak var DesTextField: UITextField!
    
    @IBOutlet weak var startPeriodTextField: UITextField!
    
    @IBOutlet weak var endPeriodTextField: UITextField!
    
    @IBOutlet weak var addBtn: UIButton!
    
    @IBOutlet weak var nextBtn: UIButton!
    
    @IBOutlet weak var tableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Experience Info"
        // Do any additional setup after loading the view.
    }
    
    
    
    // table view
    
    
    func deleteExperienceInfo(at cell: ExperienceInfoTableViewCell) {
        let indexPath = tableView.indexPath(for: cell)
    }

}

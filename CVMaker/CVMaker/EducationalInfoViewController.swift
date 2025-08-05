//
//  EducationalInfoViewController.swift
//  CVMaker
//
//  Created by haroon on 01/08/2025.
//

import UIKit

class EducationalInfoViewController: UIViewController,EducationalInfoTableViewCellDelegate, UITableViewDataSource, UITableViewDelegate {

    @IBOutlet weak var filedTextField: UITextField!
    
    @IBOutlet weak var instituteTextField: UITextField!
    
    @IBOutlet weak var gradeTextField: UITextField!
    
    @IBOutlet weak var yearTextField: UITextField!
    
    @IBOutlet weak var addBtn: UIButton!
    
    @IBOutlet weak var nextBtn: UIButton!
    
    @IBOutlet weak var tableView: UITableView!
    
    var educations: [Education] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        // main func
        loadEducationalInfo()
        
        // table view
        tableView.dataSource = self
        tableView.delegate = self
        
        
        // for keyboard
        let dismissKeyboardTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        self.view.addGestureRecognizer(dismissKeyboardTap)
    }
    
    
    // preview button
    
    @IBAction func previewBtnAction(_ sender: Any) {
        let previewcvVC = self.storyboard?.instantiateViewController(withIdentifier: "PreviewCvViewController") as! PreviewCvViewController
        
        self.navigationController?.pushViewController(previewcvVC, animated: true)
    }
    
    // add edu button
    
    @IBAction func addBtnAction(_ sender: Any) {
        
        guard let field = filedTextField.text , !field.isEmpty,
              let institute = instituteTextField.text , !institute.isEmpty,
              let grade = gradeTextField.text , !grade.isEmpty,
              let year = yearTextField.text , !year.isEmpty
        else {
            
            let alert = UIAlertController(title: "Failed", message: "Please fill all details correctly", preferredStyle: .alert)
            
            alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
            
            present(alert,animated: true)
            
            return
        }
        
        let education = Education(field: field, institute: institute, grade: grade, year: year)
        
        DispatchQueue.main.async {
            self.educations.append(education)
            self.tableView.reloadData()
            self.clearAllTextFields()
            
            self.saveEducationalInfo()
        }
    }
    
    func clearAllTextFields(){
        self.filedTextField.text = ""
        self.instituteTextField.text = ""
        self.gradeTextField.text = ""
        self.yearTextField.text = ""
        
        self.view.endEditing(true)
    }
    
    // next button
    
    @IBAction func nextBtnAction(_ sender: Any) {
//        saveEducationalInfo()
        
        let eduInfoVC = self.storyboard?.instantiateViewController(withIdentifier: "ExperienceInfoViewController") as! ExperienceInfoViewController
        
        self.navigationController?.pushViewController(eduInfoVC, animated: true)
    }
    
    
    
    // load educational info
    
    func loadEducationalInfo(){
        if let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.educationalInfo) ,
           let educations = try? JSONDecoder().decode([Education].self, from: data) {
            
            DispatchQueue.main.async {
                self.educations = educations
                self.tableView.reloadData()
            }
        }
    }
    
    
    // save educational info
    func saveEducationalInfo(){
        if let data = try? JSONEncoder().encode(self.educations){
            UserDefaults.standard.set(data, forKey: UserDefaultsKeys.educationalInfo)
        }
    }
    
    
    // table view
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        self.educations.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "educell", for: indexPath) as! EducationalInfoTableViewCell
        
        let edu = self.educations[indexPath.row]
        
        cell.delegate = self
        cell.fieldLabel.text = edu.field
        cell.instituteLabel.text = edu.institute
        cell.gradeLabel.text = edu.grade
        cell.yearLabel.text = edu.year
        
        return cell
    }
    
    
    func deleteEducationalInfo(at cell: EducationalInfoTableViewCell) {
        guard let indexPath = self.tableView.indexPath(for: cell) else {return}
        
        let alert = UIAlertController(title: "Alert", message: "Are you sure you want to delete this Education?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive, handler: {_ in
        
            self.educations.remove(at: indexPath.row)
            
            DispatchQueue.main.async {
                self.tableView.reloadData()
                self.saveEducationalInfo()
            }
            
        }))
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
    
        self.present(alert,animated: true)
    }
    
    
    func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return CGFloat(120)
    }
    
    
    
    
    // for keyboard
    
    @objc func dismissKeyboard(){
        view.endEditing(true)
    }
}

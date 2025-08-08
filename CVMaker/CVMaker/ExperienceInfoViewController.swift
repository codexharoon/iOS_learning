//
//  ExperienceInfoViewController.swift
//  CVMaker
//
//  Created by haroon on 02/08/2025.
//

import UIKit

class ExperienceInfoViewController: UIViewController,ExperienceInfoTableViewCellDelegate,UITableViewDataSource,UITableViewDelegate {
    
    @IBOutlet weak var compNameTextField: UITextField!
    
    @IBOutlet weak var jobTitleTextField: UITextField!

    @IBOutlet weak var cityTextField: UITextField!
        
    @IBOutlet weak var DesTextField: UITextField!
    
    @IBOutlet weak var startPeriodTextField: UITextField!
    
    @IBOutlet weak var endPeriodTextField: UITextField!
    
    @IBOutlet weak var addBtn: UIButton!
    
    @IBOutlet weak var nextBtn: UIButton!
    
    @IBOutlet weak var tableView: UITableView!
    
    var experiences: [Experience] = []
    
    
    @IBOutlet weak var scrollView: UIScrollView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Experience Info"
        // Do any additional setup after loading the view.
        
        // main func
        
        self.loadExperienceInfo()
        
        
        // table view
        tableView.delegate = self
        tableView.dataSource = self
        
        
        // for keyboard
        let dismissKeyboardTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        self.view.addGestureRecognizer(dismissKeyboardTap)
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    
    // preview button
    
    
    @IBAction func previewCVBtnACtion(_ sender: Any) {
        let previewcvVC = self.storyboard?.instantiateViewController(withIdentifier: "PreviewCvViewController") as! PreviewCvViewController
        
        self.navigationController?.pushViewController(previewcvVC, animated: true)
    }
    
    
    // add experience button
    
    @IBAction func addBtnAction(_ sender: Any) {
        guard let companyName = compNameTextField.text, !companyName.isEmpty,
                let jobTitle = jobTitleTextField.text, !jobTitle.isEmpty,
                let city = cityTextField.text, !city.isEmpty,
                let des = DesTextField.text, !des.isEmpty,
                let startPeriod = startPeriodTextField.text, !startPeriod.isEmpty,
                let endPeriod = endPeriodTextField.text, !endPeriod.isEmpty
        else {
            let alert = UIAlertController(title: "Failed", message: "Please fill all details correctly", preferredStyle: .alert)
            
            alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
            
            present(alert,animated: true)
            
            return
        }
        
        let experience = Experience(companyName: companyName, jobTitle: jobTitle, city: city, description: des, startPeriod: startPeriod, endPeriod: endPeriod)
        
        self.experiences.append(experience)
        
        DispatchQueue.main.async {
            self.tableView.reloadData()
            self.saveExperienceInfo()
            self.clearAllTextFields()
        }
        
    }
    
    func clearAllTextFields(){
        self.compNameTextField.text = ""
        self.jobTitleTextField.text = ""
        self.cityTextField.text = ""
        self.DesTextField.text = ""
        self.startPeriodTextField.text = ""
        self.endPeriodTextField.text = ""
        
        self.dismissKeyboard()
    }
    
    
    // next button
    
    @IBAction func nextBtnAction(_ sender: Any) {
        let SkillVC = self.storyboard?.instantiateViewController(withIdentifier: "SkillsViewController") as! SkillsViewController
        
        self.navigationController?.pushViewController(SkillVC, animated: true)
    }
    
    // save experience info to user defaults
    
    func saveExperienceInfo(){
        if let data = try? JSONEncoder().encode(experiences){
            UserDefaults.standard.set(data, forKey: UserDefaultsKeys.experienceInfo)
        }
    }
    
    
    // load experience info from user Defaults
    
    func loadExperienceInfo(){
        if let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.experienceInfo),
           let experiences = try? JSONDecoder().decode([Experience].self, from: data){
            
            DispatchQueue.main.async {
                self.experiences = experiences
                self.tableView.reloadData()
            }
        }
    }
    
    
    
    // table view
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return experiences.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "expcell", for: indexPath) as! ExperienceInfoTableViewCell
        
        let experience = experiences[indexPath.row]
        
        cell.delegate = self
        cell.companyNameLabel.text = experience.companyName
        cell.jobTitleLabel.text = experience.jobTitle
        cell.cityLabel.text = experience.city
        cell.DescriptionLabel.text = experience.description
        cell.startPeriodLabel.text = experience.startPeriod
        cell.endPeriodLabel.text = experience.endPeriod
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        CGFloat(180)
    }
    
    
    func deleteExperienceInfo(at cell: ExperienceInfoTableViewCell) {
        guard let indexPath = tableView.indexPath(for: cell) else {return}
        
        let alert = UIAlertController(title: "Alert", message: "Are you sure you want to delete this experience?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive, handler: {_ in
        
            DispatchQueue.main.async {
                self.experiences.remove(at: indexPath.row)
                self.tableView.reloadData()
                self.saveExperienceInfo()
            }
            
        }))
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
    
        self.present(alert,animated: true)
    }
    
    
    
    // for keyboard
    
    @objc func dismissKeyboard(){
        self.view.endEditing(true)
    }
    
    @objc func keyboardWillShow(notification : Notification){
        if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
            
            let bottomInset = keyboardFrame.height - view.safeAreaInsets.bottom
            
            scrollView.contentInset.bottom = bottomInset
            scrollView.verticalScrollIndicatorInsets.bottom = bottomInset
            
        }
    }
    
    @objc func keyboardWillHide(){
        scrollView.contentInset.bottom = 0
    }

}

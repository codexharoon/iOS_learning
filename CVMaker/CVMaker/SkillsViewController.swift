//
//  SkillsViewController.swift
//  CVMaker
//
//  Created by haroon on 08/08/2025.
//

import UIKit

class SkillsViewController: UIViewController, UITableViewDelegate,UITableViewDataSource,SkillsTableViewCellDelegate {
    
    @IBOutlet weak var skillTextField: UITextField!
    
    @IBOutlet weak var addSkillBtn: UIButton!
    
    @IBOutlet weak var skillsTableView: UITableView!
    var skills : [Skill] = []
    
    
    @IBOutlet weak var previewCvBtn: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Skills Info"
        // Do any additional setup after loading the view.
        
        skillsTableView.delegate = self
        skillsTableView.dataSource = self
        
        loadAllSkills()
    }
    
    
    // preview cv btn
    
    
    @IBAction func previewCvBtnAction(_ sender: Any) {
        let previewcvVC = self.storyboard?.instantiateViewController(withIdentifier: "PreviewCvViewController") as! PreviewCvViewController
        
        navigationController?.pushViewController(previewcvVC, animated: true)
    }
    
    
    // add skill

    @IBAction func addSkillBtnAction(_ sender: Any) {
        guard let skillName = skillTextField.text , !skillName.isEmpty else {
            let alert = UIAlertController(title: "Failed", message: "Please fill all details correctly", preferredStyle: .alert)
            
            alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
            
            present(alert,animated: true)
            
            return
        }
        
        let skill = Skill(skillName: skillName)
        
        self.skills.append(skill)
        
        DispatchQueue.main.async {
            self.skillsTableView.reloadData()
            self.saveSkills()
            self.skillTextField.text = ""
        }
    }
    
    
    // load skills
    
    func loadAllSkills(){
        if let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.skillsInfo),
           let skills = try? JSONDecoder().decode([Skill].self, from: data){
            
            self.skills = skills
            
            DispatchQueue.main.async {
                self.skillsTableView.reloadData()
            }
        }
    }
    
    
    
    // save skill
    
    func saveSkills(){
        if let data = try? JSONEncoder().encode(self.skills){
            UserDefaults.standard.set(data, forKey: UserDefaultsKeys.skillsInfo)
        }
    }
    
    
    // table view
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.skills.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "skillscell", for: indexPath) as! SkillsTableViewCell
        
        let skill = self.skills[indexPath.row]
        
        cell.delegate = self
        cell.skillNameLabel.text = skill.skillName
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func didTapDeleteSkillBtn(at cell: SkillsTableViewCell) {
        guard let indexPath = self.skillsTableView.indexPath(for: cell) else { return }
        
        self.skills.remove(at: indexPath.row)
        self.skillsTableView.deleteRows(at: [indexPath], with: .fade)
        self.saveSkills()
    }
}

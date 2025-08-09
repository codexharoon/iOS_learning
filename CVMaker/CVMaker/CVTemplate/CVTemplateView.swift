//
//  CVTemplateView.swift
//  CVMaker
//
//  Created by haroon on 04/08/2025.
//

import UIKit

class CVTemplateView: UIView, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    @IBOutlet weak var PersonalDataTitleLabel: UILabel!
    
    @IBOutlet weak var personalNameTitleLabel: UILabel!
    @IBOutlet weak var personalNameDataLabel: UILabel!
    @IBOutlet weak var personalEmailTitleLabel: UILabel!
    @IBOutlet weak var personalEmailDataLabel: UILabel!
    @IBOutlet weak var personalPhoneTitleLabel: UILabel!
    @IBOutlet weak var personalPhoneDataLabel: UILabel!
    @IBOutlet weak var persoanlProfessionTitleLabel: UILabel!
    @IBOutlet weak var personalProfessionDataLabel: UILabel!
    
    @IBOutlet weak var cvProfilePic: UIImageView!
    
    @IBOutlet weak var educationDataTitleLabel: UILabel!
    @IBOutlet weak var educationDataTitleLabelHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var educationCollectionView: UICollectionView!
    @IBOutlet weak var educationCollectionViewHeightConstraint: NSLayoutConstraint!
    var educations : [Education] = []
    
    @IBOutlet weak var experienceDataTitleLabel: UILabel!
    @IBOutlet weak var experienceDataTitleLabelHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var experienceCollectionView: UICollectionView!
    @IBOutlet weak var experienceCollectionViewHeightConstraint: NSLayoutConstraint!
    var experiences : [Experience] = []
    
    
    
    @IBOutlet weak var skillsDataTitleLabel: UILabel!
    @IBOutlet weak var skillsDataTitleLabelHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var skillsCollectionView: UICollectionView!
    @IBOutlet weak var skillsCollectionViewHeightConstraint: NSLayoutConstraint!
    var skills : [Skill] = []
    
    
    
    @IBOutlet weak var scrollView: UIScrollView!
    
    override func layoutSubviews() {
        super.layoutSubviews()
        self.cvProfilePic.layer.cornerRadius = self.cvProfilePic.bounds.height / 2
        self.cvProfilePic.clipsToBounds = true
    }

    
    func setupEducationCollectionView(){
        let nib = UINib(nibName: "EducationCell", bundle: nil)
        
        educationCollectionView.register(nib, forCellWithReuseIdentifier: "educell")
        educationCollectionView.delegate = self
        educationCollectionView.dataSource = self
    }
    
    
    func setupExperienceCollectionView(){
        let expNib = UINib(nibName: "ExperienceCell", bundle: nil)
        
        experienceCollectionView.register(expNib, forCellWithReuseIdentifier: "expcell")
        experienceCollectionView.delegate = self
        experienceCollectionView.dataSource = self
    }
    
    
    func setupSkillsCollectionView(){
        let skillNib = UINib(nibName: "SkillsCell", bundle: nil)
        
        self.skillsCollectionView.register(skillNib, forCellWithReuseIdentifier: "skillcell")
        self.skillsCollectionView.delegate = self
        self.skillsCollectionView.dataSource = self
    }
    
    
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == self.educationCollectionView{
            return self.educations.count
        }
        else if collectionView == self.experienceCollectionView{
            return self.experiences.count
        }
        else if collectionView == self.skillsCollectionView{
            return self.skills.count
        }
        
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == self.educationCollectionView{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "educell", for: indexPath) as! EducationCell
            
            let edu = self.educations[indexPath.item]
            
            cell.setData(edu: edu)
            
            return cell
        }
        else if collectionView == self.experienceCollectionView{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "expcell", for: indexPath) as! ExperienceCell
            
            let exp = self.experiences[indexPath.item]
            
            cell.setData(exp: exp)
            
            return cell
        }
        else if collectionView == self.skillsCollectionView{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "skillcell", for: indexPath) as! SkillsCell
            
            let skill = self.skills[indexPath.item]
            
            cell.skillNameLabel.text = skill.skillName
            
            return cell
        }
        
        return UICollectionViewCell()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == self.educationCollectionView{
            return CGSize(width: collectionView.frame.width, height: 100)
        }
        else if collectionView == self.experienceCollectionView{
            return CGSize(width: collectionView.frame.width, height: 130)
        }
        else if collectionView == self.skillsCollectionView{
            return CGSize(width: collectionView.frame.width, height: 40)
        }
        
        return CGSize.zero
        
    }
    
    func updateEducationCollectionViewHeight(){
        let itemHeight : CGFloat = 100
        let spacing : CGFloat = 10
        
        let totalItem = self.educations.count
        
        let totalHeight = CGFloat(totalItem) * itemHeight + CGFloat(totalItem - 1) * spacing
        
        self.educationCollectionViewHeightConstraint.constant = totalHeight
        
        educationCollectionView.layoutIfNeeded()
    }
    
    func updateExperienceCollectionViewHeight(){
        let itemHeight : CGFloat = 130
//        let itemHeight = self.experienceCollectionView.collectionViewLayout.collectionViewContentSize.height
        let spacing : CGFloat = 10
        
        let totalItem = self.experiences.count
        
        let totalHeight = CGFloat(totalItem) * itemHeight + CGFloat(totalItem - 1) * spacing
        
        self.experienceCollectionViewHeightConstraint.constant = totalHeight
        self.experienceCollectionView.layoutIfNeeded()
    }
    
    
    func updateSkillsCollectionViewHeight(){
        let itemHeight : CGFloat = 40
        let spacing : CGFloat = 10
        let totalItems = CGFloat(self.skills.count)
        
        let totalHeight = totalItems * itemHeight + (totalItems - 1) * spacing
        
        self.skillsCollectionViewHeightConstraint.constant = totalHeight
        self.skillsCollectionView.layoutIfNeeded()
    }
    
    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */
    
    
    // personal info
    
    func loadPersonalInfo(){
        if let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.personalInfo),
           let info = try? JSONDecoder().decode(PersonalInfo.self, from: data){
            
//            DispatchQueue.main.async {
                self.personalNameDataLabel.text = info.fullName
                self.personalEmailDataLabel.text = info.email
                self.personalPhoneDataLabel.text = info.phone
                self.personalProfessionDataLabel.text = info.profession
                
                if let image = info.profileImageData {
                    self.cvProfilePic.image = UIImage(data: image)
                    
                    self.cvProfilePic.layer.cornerRadius = self.cvProfilePic.frame.height / 2
                }
//            }
        }
    }
    
    
    // education info
    
    
    func loadEducationalInfo(){
        if let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.educationalInfo),
           let educations = try? JSONDecoder().decode([Education].self, from: data){
            
            self.educations = educations
            
//            if self.educations.count == 0{
//                self.noEducationFound()
//            }
//            else {
//                DispatchQueue.main.async {
                    self.educationCollectionView.reloadData()
                    self.updateEducationCollectionViewHeight()
                    
//                    self.educationDataTitleLabel.isHidden = false
//                    self.educationCollectionView.isHidden = false
//                    
//                    self.educationDataTitleLabelHeightConstraint.constant = 25
//                    self.layoutIfNeeded()
//                }
//            }
            
        }
//        else {
//            self.noEducationFound()
//        }
    }
    
//    func noEducationFound(){
//        DispatchQueue.main.async {
//            self.educationDataTitleLabel.isHidden = true
//            self.educationCollectionView.isHidden = true
//            self.educationCollectionViewHeightConstraint.constant = 0
//            self.educationCollectionView.layoutIfNeeded()
//            self.educationDataTitleLabelHeightConstraint.constant = 0
//            self.layoutIfNeeded()
//            
//        }
//    }
    
    
    
    // experience info
    
    func loadExperienceInfo(){
        if let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.experienceInfo) ,
           let experiences = try? JSONDecoder().decode([Experience].self, from: data){
            
            self.experiences = experiences
            
//            if self.experiences.count == 0{
//                self.noExperienceFound()
//            }
//            else {
//                DispatchQueue.main.async {
                    self.experienceCollectionView.reloadData()
                    self.updateExperienceCollectionViewHeight()
                    
//                    self.experienceDataTitleLabel.isHidden = false
//                    self.experienceCollectionView.isHidden = false
//                    
//                    self.experienceDataTitleLabelHeightConstraint.constant = 25
//                    self.layoutIfNeeded()
//                }
//            }
            
        }
//        else{
//            self.noExperienceFound()
//        }
    }
    
//    func noExperienceFound(){
//        DispatchQueue.main.async {
//            self.experienceDataTitleLabel.isHidden = true
//            self.experienceCollectionView.isHidden = true
//            self.experienceCollectionViewHeightConstraint.constant = 0
//            self.experienceCollectionView.layoutIfNeeded()
//            self.experienceDataTitleLabelHeightConstraint.constant = 0
//            self.layoutIfNeeded()
//        }
//    }
    
    
    
    // skills info
    
    func loadSkillsInfo(){
        if let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.skillsInfo),
           let skills = try? JSONDecoder().decode([Skill].self, from: data){
            
            self.skills = skills
            
//            if self.skills.count == 0{
//                self.noSkillsFound()
//            }
//            else {
//            DispatchQueue.main.async {
                self.skillsCollectionView.reloadData()
                self.updateSkillsCollectionViewHeight()
                
//                self.skillsDataTitleLabel.isHidden = false
//                self.skillsCollectionView.isHidden = false
//
//                self.skillsDataTitleLabelHeightConstraint.constant = 25
//                self.layoutIfNeeded()
//            }
//        }
        }
//        else{
//            self.noSkillsFound()
//        }
    }
    
//    func noSkillsFound(){
//        DispatchQueue.main.async {
//            self.skillsDataTitleLabel.isHidden = true
//            self.skillsCollectionView.isHidden = true
//            self.skillsCollectionViewHeightConstraint.constant = 0
//            self.skillsCollectionView.layoutIfNeeded()
//            self.skillsDataTitleLabelHeightConstraint.constant = 0
//            self.layoutIfNeeded()
//        }
//    }

}

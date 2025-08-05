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
    

    @IBOutlet weak var educationCollectionView: UICollectionView!
    
    @IBOutlet weak var educationCollectionViewHeightConstraint: NSLayoutConstraint!
    
    var educations : [Education] = []
    
    func setupCollectionView(){
        let nib = UINib(nibName: "EducationCell", bundle: nil)
        
        educationCollectionView.register(nib, forCellWithReuseIdentifier: "educell")
        educationCollectionView.delegate = self
        educationCollectionView.dataSource = self
    }
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return educations.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "educell", for: indexPath) as! EducationCell
        
        let edu = self.educations[indexPath.item]
        
        cell.setData(edu: edu)
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: 120)
    }
    
    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */
    
    
    func loadPersonalInfo(){
        if let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.personalInfo),
           let info = try? JSONDecoder().decode(PersonalInfo.self, from: data){
            
            DispatchQueue.main.async {
                self.personalNameDataLabel.text = info.fullName
                self.personalEmailDataLabel.text = info.email
                self.personalPhoneDataLabel.text = info.phone
                self.personalProfessionDataLabel.text = info.profession
                
                if let image = info.profileImageData {
                    self.cvProfilePic.image = UIImage(data: image)
                    
                    self.cvProfilePic.layer.cornerRadius = self.cvProfilePic.frame.height / 2
                }
            }
        }
    }
    
    
    func loadEducationalInfo(){
        if let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.educationalInfo),
           let educations = try? JSONDecoder().decode([Education].self, from: data){
            
            self.educations = educations
            
            DispatchQueue.main.async {
                self.educationCollectionView.reloadData()
                self.updateCollectionViewHeight()
            }
        }
        
    }
    
    func updateCollectionViewHeight(){
        let itemHeight : CGFloat = 120
        let spacing : CGFloat = 10
        
        let totalItem = self.educations.count
        
        let totalHeight = CGFloat(totalItem) * itemHeight + CGFloat(totalItem - 1) * spacing
        
        self.educationCollectionViewHeightConstraint.constant = totalHeight
        
        educationCollectionView.layoutIfNeeded()
    }

}

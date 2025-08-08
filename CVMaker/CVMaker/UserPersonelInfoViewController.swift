//
//  UserPersonelInfoViewController.swift
//  CVMaker
//
//  Created by haroon on 31/07/2025.
//

import UIKit

class UserPersonelInfoViewController: UIViewController,UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    @IBOutlet weak var scrollView: UIScrollView!
    
    @IBOutlet weak var previewBtn: UIButton!
    
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var removeProfileImageBtn: UIButton!
    var isProfileImageRemoved : Bool = false
//    var isProfileImageChanged : Bool = false
    var defaultImage : UIImage?
    
    @IBOutlet weak var fullNameTextFiled: UITextField!
    
    @IBOutlet weak var emailTextField: UITextField!
    
    @IBOutlet weak var phoneTextField: UITextField!
    
    @IBOutlet weak var professionTextFiled: UITextField!
    
    @IBOutlet weak var nextBtn: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        // discard button
        let discardBtn = UIBarButtonItem(title: "Discard", style: .plain, target: self, action: #selector(discardBtnAction))
        self.navigationItem.leftBarButtonItem = discardBtn
        
        // profile image
        defaultImage = UIImage(systemName: "person.crop.circle.badge.plus")
        
        profileImageView.layer.cornerRadius = profileImageView.frame.height / 2
        let selectImageTap = UITapGestureRecognizer(target: self, action: #selector(selectImage))
        self.profileImageView.isUserInteractionEnabled = true
        self.profileImageView.addGestureRecognizer(selectImageTap)
        
        self.removeProfileImageBtn.isHidden = true
        
        // load data from user defaults
        loadPersonalnfo()
        
        // for keyboard
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        let dismissKeyboardTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        self.view.addGestureRecognizer(dismissKeyboardTap)

    }
    
    // discard userdefault data when go back to home
    
    @objc func discardBtnAction(){
        // discard alert
        let alert = UIAlertController(title: "Discard Data?", message: "Going back will discard all your entered data. Are you sure?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        
        alert.addAction(UIAlertAction(title: "Discard", style: .destructive, handler: {_ in
            
//            UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier!)
//            
//            UserDefaults.standard.synchronize()
            
            self.navigationController?.popToRootViewController(animated: true)
        
        }))
        
        self.present(alert,animated: true)
    }
    
    
    
    // preview button
    
    @IBAction func previewBtnAction(_ sender: UIButton) {
        savePersonalInfo()
        
        let previewcvVC = self.storyboard?.instantiateViewController(withIdentifier: "PreviewCvViewController") as! PreviewCvViewController
        
        navigationController?.pushViewController(previewcvVC, animated: true)
    }
    
    
    // remove profile image button
    
    @IBAction func removeProfileImageBtnAction(_ sender: Any) {
        //person.crop.circle.badge.plus
        
        DispatchQueue.main.async {
            self.isProfileImageRemoved = true
            self.profileImageView.image = self.defaultImage
            self.removeProfileImageBtn.isHidden = true
        }
    }
    
    
    @IBAction func nextBtnAction(_ sender: Any) {
        savePersonalInfo()
        
        let educationInfoVC = self.storyboard?.instantiateViewController(withIdentifier: "EducationalInfoViewController") as! EducationalInfoViewController
        
        self.navigationController?.pushViewController(educationInfoVC, animated: true)
    }
    
    
    // select profile image
    
    @objc func selectImage(){
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        picker.isEditing = true
        
        self.present(picker,animated: true)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        
        if let image = info[.editedImage] as? UIImage{
            DispatchQueue.main.async {
                self.profileImageView.image = image
                self.removeProfileImageBtn.isHidden = false
//                self.isProfileImageChanged = true
            }
        }
        else if let ogImage = info[.originalImage] as? UIImage {
            DispatchQueue.main.async {
                self.profileImageView.image = ogImage
                self.removeProfileImageBtn.isHidden = false
//                self.isProfileImageChanged = true
            }
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
    
    
    // load personal info
    
    func loadPersonalnfo(){
        if let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.personalInfo),
           let info = try? JSONDecoder().decode(PersonalInfo.self,from: data) {
            
            DispatchQueue.main.async{
                self.fullNameTextFiled.text = info.fullName
                self.emailTextField.text = info.email
                self.phoneTextField.text = info.phone
                self.professionTextFiled.text = info.profession
                
                if let imageData = info.profileImageData {
                    self.profileImageView.image = UIImage(data: imageData)
                    self.removeProfileImageBtn.isHidden = false
                }
                else{
                    self.removeProfileImageBtn.isHidden = true
                }
            }
            
            print(info)
        }
    }
    
    
    // save personal info
    
    func savePersonalInfo(){
        let imageData : Data?
        
//        if isProfileImageRemoved || !isProfileImageChanged {
        if isProfileImageRemoved {
            imageData = nil
        }
        else {
            imageData = self.profileImageView.image?.jpegData(compressionQuality: 0.8)
        }
        
        let info = PersonalInfo(
            fullName : self.fullNameTextFiled.text ?? "",
            email : self.emailTextField.text ?? "",
            phone : self.phoneTextField.text ?? "",
            profession : self.professionTextFiled.text ?? "",
            profileImageData: imageData
        )
        
        print(info)
        
        if let data = try? JSONEncoder().encode(info){
            UserDefaults.standard.set(data, forKey: UserDefaultsKeys.personalInfo)
        }
    }
    
    
    // for keyboard
    
    @objc func dismissKeyboard(){
        view.endEditing(true)
    }
    
    @objc func keyboardWillShow(_ notification: Notification) {
        if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
            let bottomInset = keyboardFrame.height - view.safeAreaInsets.bottom
            scrollView.contentInset.bottom = bottomInset
            scrollView.verticalScrollIndicatorInsets.bottom = bottomInset
        }
    }

    @objc func keyboardWillHide(_ notification: Notification) {
        scrollView.contentInset.bottom = 0
    }

}

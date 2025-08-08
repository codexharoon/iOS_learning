//
//  PreviewCvViewController.swift
//  CVMaker
//
//  Created by haroon on 04/08/2025.
//

import UIKit

class PreviewCvViewController: UIViewController {
    var cvTemplateView : CVTemplateView?

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        let savePdfBtn = UIBarButtonItem(title: "Save (.pdf)", style: .done, target: self, action: #selector(savePdfBtnAction))
        self.navigationItem.rightBarButtonItem = savePdfBtn
        
        if let CVTemplateView = Bundle.main.loadNibNamed("CVTemplateView", owner: nil, options: nil)?.first as? CVTemplateView {
            
            CVTemplateView.frame = view.frame
            CVTemplateView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            
            CVTemplateView.loadPersonalInfo()
            
            CVTemplateView.setupEducationCollectionView()
            CVTemplateView.loadEducationalInfo()
            
            CVTemplateView.setupExperienceCollectionView()
            CVTemplateView.loadExperienceInfo()
            
            CVTemplateView.setupSkillsCollectionView()
            CVTemplateView.loadSkillsInfo()
            
            self.cvTemplateView = CVTemplateView
            
            view.addSubview(CVTemplateView)
        }
        
    }
    
    
    @objc func savePdfBtnAction() {
        
        guard let cvTemplateView = self.cvTemplateView else {return}

        cvTemplateView.frame = CGRect(x: 0, y: 0, width: 595, height: 1400)
        cvTemplateView.layoutIfNeeded()
        
        self.renderPDF(from: cvTemplateView, fileName: "cv_\(Date().timeIntervalSince1970)")
    }
    
    func renderPDF(from view: UIView, fileName: String) {
        let pdfPageFrame = view.bounds
        let pdfData = NSMutableData()

        UIGraphicsBeginPDFContextToData(pdfData, pdfPageFrame, nil)
        UIGraphicsBeginPDFPage()

        guard let pdfContext = UIGraphicsGetCurrentContext() else {
            print("❌ Failed to get PDF context")
            return
        }

        view.layer.render(in: pdfContext)
        UIGraphicsEndPDFContext()

        // Save to documents
        let docDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        
        let folderName = "CV Maker"
        
        let folderUrl = docDir.appendingPathComponent(folderName)
        
        if !FileManager.default.fileExists(atPath: folderUrl.path){
            do {
                try FileManager.default.createDirectory(at: folderUrl, withIntermediateDirectories: true, attributes: nil)
                print("CV Maker Dir Created!")
            }
            catch let error {
                print(error.localizedDescription)
                print("failed to create CV Maker Dir")
            }
        }
        
        let pdfFilePath = folderUrl.appendingPathComponent("\(fileName).pdf")

        do {
            try pdfData.write(to: pdfFilePath)
            print("✅ PDF Saved at: \(pdfFilePath)")
            
            let alert = UIAlertController(title: "Success", message: "Your CV has been saved to \"Files > CV Maker!\"", preferredStyle: .alert)
            
            alert.addAction(UIAlertAction(title: "OK", style: .default,handler: {
                _ in
                
//                UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier!)
//                
//                UserDefaults.standard.synchronize()
                
                self.navigationController?.popToRootViewController(animated: true)
                
//                self.tabBarController?.selectedIndex = 1
            }))
            
            present(alert,animated: true)
        } catch {
            
            print("❌ Error saving PDF: \(error)")
            let alert = UIAlertController(title: "Failed", message: "An Error occured while saving your CV!", preferredStyle: .alert)
            
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            
            present(alert,animated: true)
        }
    }



}

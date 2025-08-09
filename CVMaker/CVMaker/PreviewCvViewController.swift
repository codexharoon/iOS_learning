//
//  PreviewCvViewController.swift
//  CVMaker
//
//  Created by haroon on 04/08/2025.
//

import UIKit
import PDFKit

class PreviewCvViewController: UIViewController {
    var cvTemplateView : CVTemplateView?
    var pdfView : PDFView!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "CV Preview"
        // Do any additional setup after loading the view.
        
        let savePdfBtn = UIBarButtonItem(title: "Save (.pdf)", style: .done, target: self, action: #selector(savePdfBtnAction))
        self.navigationItem.rightBarButtonItem = savePdfBtn
        
        
        self.pdfView = PDFView()
        pdfView.translatesAutoresizingMaskIntoConstraints = false
        pdfView.autoScales = true
        
        view.addSubview(pdfView)
        
        NSLayoutConstraint.activate([
            pdfView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            pdfView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            pdfView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            pdfView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
        ])
         
        generatePdfPreview()
    }
    
    
    
    func generatePdfPreview(){
        guard let cvView = Bundle.main.loadNibNamed("CVTemplateView", owner: nil, options: nil)?.first as? CVTemplateView else {
                    return
        }

        // Load all sections
        cvView.loadPersonalInfo()
        cvView.setupEducationCollectionView()
        cvView.loadEducationalInfo()
        cvView.setupExperienceCollectionView()
        cvView.loadExperienceInfo()
        cvView.setupSkillsCollectionView()
        cvView.loadSkillsInfo()

        // Set size for rendering (A4 ratio example)
        let pdfWidth: CGFloat = 1000
        let pdfHeight: CGFloat = 1414
        cvView.frame = CGRect(x: 0, y: 0, width: pdfWidth, height: pdfHeight)
        cvView.layoutIfNeeded()

        // Render into PDF data (in-memory)
        let pdfData = NSMutableData()
        UIGraphicsBeginPDFContextToData(pdfData, cvView.bounds, nil)
        UIGraphicsBeginPDFPage()
//        cvView.drawHierarchy(in: cvView.bounds, afterScreenUpdates: true)
        if let context = UIGraphicsGetCurrentContext(){
            cvView.layer.render(in: context)
        }
        UIGraphicsEndPDFContext()
        
        // Load into PDFView without saving
        if let document = PDFDocument(data: pdfData as Data){
            pdfView.document = document
        }
    }

    
    @objc func savePdfBtnAction() {
        guard let cvView = Bundle.main.loadNibNamed("CVTemplateView", owner: nil, options: nil)?.first as? CVTemplateView else {
            return
        }

        cvView.loadPersonalInfo()
        
        cvView.setupEducationCollectionView()
        cvView.loadEducationalInfo()
        
        cvView.setupExperienceCollectionView()
        cvView.loadExperienceInfo()
        
        cvView.setupSkillsCollectionView()
        cvView.loadSkillsInfo()
        
        cvView.loadPersonalInfo()
        
        
        let pdfWidth: CGFloat = 1000
        let pdfHeight: CGFloat = 1414
        cvView.frame = CGRect(x: 0, y: 0, width: pdfWidth, height: pdfHeight)
        cvView.layoutIfNeeded()
        
        renderPDF(from: cvView, fileName: "cv_\(Date().timeIntervalSince1970)")
    }


    func renderPDF(from view: UIView, fileName: String) {
        let pdfPageFrame = view.bounds
        let pdfData = NSMutableData()

        UIGraphicsBeginPDFContextToData(pdfData, pdfPageFrame, nil)
        UIGraphicsBeginPDFPage()

        // drawHierarchy works better for complex views
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)

        UIGraphicsEndPDFContext()

        // Save into "CV Maker" directory
        let docDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let folderUrl = docDir.appendingPathComponent("CV Maker")

        if !FileManager.default.fileExists(atPath: folderUrl.path) {
            try? FileManager.default.createDirectory(at: folderUrl, withIntermediateDirectories: true)
        }

        let pdfFilePath = folderUrl.appendingPathComponent("\(fileName).pdf")

        do {
            try pdfData.write(to: pdfFilePath)
            print("✅ PDF Saved at: \(pdfFilePath)")

//            let alert = UIAlertController(
//                title: "Success",
//                message: "Your CV has been saved to \"Files > CV Maker!\"",
//                preferredStyle: .alert
//            )
//            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
//                self.navigationController?.popToRootViewController(animated: true)
//            })
//            present(alert, animated: true)
            
            let activityVC = UIActivityViewController(activityItems: [pdfFilePath], applicationActivities: nil)
            
            activityVC.popoverPresentationController?.barButtonItem = navigationItem.rightBarButtonItem
            
            self.present(activityVC,animated: true)

        } catch {
            print("❌ Error saving PDF: \(error)")
        }
    }




}

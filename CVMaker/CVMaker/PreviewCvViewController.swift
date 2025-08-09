//
//  PreviewCvViewController.swift
//  CVMaker
//
//  Created by haroon on 04/08/2025.
//

import UIKit
import PDFKit

class PreviewCvViewController: UIViewController, UIDocumentPickerDelegate {
    var cvTemplateView : CVTemplateView?
    var pdfView : PDFView!

    override func viewDidLoad() {
        super.viewDidLoad()
//        title = "CV Preview"
        // Do any additional setup after loading the view.
        
        let savePdfBtn = UIBarButtonItem(title: "Save (.pdf)", style: .done, target: self, action: #selector(savePdfBtnAction))
        self.navigationItem.rightBarButtonItem = savePdfBtn
        
        
        self.pdfView = PDFView()
        pdfView.translatesAutoresizingMaskIntoConstraints = false
        
        if UIDevice.current.userInterfaceIdiom == .phone{
            pdfView.autoScales = true
        }
        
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
        let alert = UIAlertController(title: "Save CV",
                                       message: "Where do you want to save your CV?",
                                       preferredStyle: .actionSheet)

        alert.addAction(UIAlertAction(title: "Save to \"My CVs\"", style: .default) { _ in
            self.saveToCVMakerFolder()
        })

        alert.addAction(UIAlertAction(title: "Save to \"Files\"", style: .default) { _ in
            self.saveToFilesPicker()
        })

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))

        // For iPad (ActionSheet needs sourceView/sourceRect)
        if let popoverController = alert.popoverPresentationController {
            popoverController.barButtonItem = self.navigationItem.rightBarButtonItem
        }

        present(alert, animated: true)
    }

    private func saveToCVMakerFolder() {
        guard let pdfData = generatePdfData() else { return }
        
        let docDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        
        let folderUrl = docDir.appendingPathComponent("CV Maker")
        try? FileManager.default.createDirectory(at: folderUrl, withIntermediateDirectories: true)

        let fileURL = folderUrl.appendingPathComponent("cv_\(Date().timeIntervalSince1970).pdf")
        
        do {
            try pdfData.write(to: fileURL)
            print("✅ Saved at \(fileURL)")

            let alert = UIAlertController(title: "Success",
                                          message: "Your CV has been Saved to \"My CVs\"",
                                          preferredStyle: .alert)
            
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                //            UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier!)
                //            UserDefaults.standard.synchronize()
                self.navigationController?.popToRootViewController(animated: true)
            })
            
            present(alert, animated: true)
        } catch {
            print("❌ Error saving PDF: \(error)")
        }
    }

    private func saveToFilesPicker() {
        guard let pdfData = generatePdfData() else { return }

        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("cv_\(Date().timeIntervalSince1970).pdf")
        
        try? pdfData.write(to: tempURL)

        let picker = UIDocumentPickerViewController(forExporting: [tempURL])
        picker.delegate = self
        
        present(picker, animated: true)
    }

    private func generatePdfData() -> Data? {
        guard let cvView = Bundle.main.loadNibNamed("CVTemplateView", owner: nil, options: nil)?.first as? CVTemplateView else {
            return nil
        }

        cvView.loadPersonalInfo()
        cvView.setupEducationCollectionView()
        cvView.loadEducationalInfo()
        cvView.setupExperienceCollectionView()
        cvView.loadExperienceInfo()
        cvView.setupSkillsCollectionView()
        cvView.loadSkillsInfo()

        let pdfWidth: CGFloat = 1000
        let pdfHeight: CGFloat = 1414
        cvView.frame = CGRect(x: 0, y: 0, width: pdfWidth, height: pdfHeight)
        cvView.layoutIfNeeded()

        let pdfData = NSMutableData()
        UIGraphicsBeginPDFContextToData(pdfData, cvView.bounds, nil)
        UIGraphicsBeginPDFPage()
        cvView.drawHierarchy(in: cvView.bounds, afterScreenUpdates: true)
        UIGraphicsEndPDFContext()

        return pdfData as Data
    }


    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        print("File saved to \(urls)")
        
        dismiss(animated: true)
        
        let alert = UIAlertController(
            title: "Success",
            message: "Your CV has been saved to \"Files\"!",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            
//            UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier!)
//            UserDefaults.standard.synchronize()
            
            self.navigationController?.popToRootViewController(animated: true)
        })
        
        present(alert, animated: true)
    
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        controller.dismiss(animated: true)
    }


}

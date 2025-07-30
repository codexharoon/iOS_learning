//
//  ExtractTextViewController.swift
//  ImageScannertoTextPdf
//
//  Created by haroon on 25/07/2025.
//

import UIKit
import Vision

class ExtractTextViewController: UIViewController {
    
//    var imageToExtractText : UIImage?
    
    var imagesToExtractText : [UIImage] = []
    
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var extractedText: UITextView!
    
    @IBOutlet weak var saveFileBtn: UIButton!
    
    var activityIndicator : UIActivityIndicatorView!
    
    @IBOutlet weak var scrollview: UIScrollView!
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        NotificationCenter.default.removeObserver(self)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.view.isUserInteractionEnabled = false
        titleLabel.isHidden = true
        extractedText.isHidden = true
        saveFileBtn.isHidden = true
        
        // activity indicator
        
        activityIndicator = UIActivityIndicatorView()
        
        activityIndicator?.style = .large
        activityIndicator?.center = view.center
        activityIndicator?.hidesWhenStopped = true
        activityIndicator?.color = .gray
        
        self.view.addSubview(activityIndicator)
        self.view.bringSubviewToFront(activityIndicator)
        
        // main func
        
        extractTextFromImages()
        
        // text view
        
        extractedText.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.3)
        extractedText.layer.cornerRadius = 10
        
        // for keyboard dismiss
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
        
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        
        let flexiblespace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        
        let doneBtn = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissKeyboard))
        
        toolbar.items = [flexiblespace, doneBtn]
        
        extractedText.inputAccessoryView = toolbar
    }
    
    
    // save txt file
    
    @IBAction func saveFileBtnAction(_ sender: Any) {
        guard let text = extractedText.text else {return}
        
        if text.isEmpty {
            let alert = UIAlertController(title: "Failed", message: "No text to save!", preferredStyle: .alert)
            
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            
            present(alert,animated: true)
            
            return
        }
        
        let fileManager = FileManager.default
        let docDir = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        
        let safeText = text.trimmingCharacters(in: .whitespacesAndNewlines).components(separatedBy: .alphanumerics.inverted).joined().prefix(10)
        
        let fileName = "\(safeText)_\(Date().timeIntervalSince1970).txt"
        let fileUrl = docDir.appendingPathComponent(fileName)
        
        let data = text.data(using: .utf8)
        
        do{
            try data?.write(to: fileUrl)
            
            print("file saved to \(fileUrl.path)")
            
            let alert = UIAlertController(title: "Success", message: "Your file has been saved!", preferredStyle:   .alert)
            
            alert.addAction(UIAlertAction(title: "OK", style: .default,handler: {
                _ in
                
                self.navigationController?.popToRootViewController(animated: true)
            }))
            
            present(alert,animated: true)
        }
        catch let error {
            print(error.localizedDescription)
            
            let alert = UIAlertController(title: "Failed", message: "An Error occured while saving your file!", preferredStyle:   .alert)
            
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            
            present(alert,animated: true)
        }
        
    }
    
    
//    func extractTextFromImage(){
//        guard let image = imageToExtractText else {
//            return
//        }
//        
//        self.activityIndicator.startAnimating()
//        
//        extractText(from: image, completion: {text in
//            
//            DispatchQueue.main.async {
//                self.extractedText.text = text ?? ""
//                
//                self.activityIndicator.stopAnimating()
//                
//                self.titleLabel.isHidden = false
//                self.extractedText.isHidden = false
//                self.saveFileBtn.isHidden = false
//                self.view.isUserInteractionEnabled = true
//            }
//                
//        })
//
//    }
    
    
    func extractTextFromImages(){
        self.activityIndicator.startAnimating()
        
        let dispatchGroup = DispatchGroup()
        
        var allTexts : [String] = []
        
        for image in self.imagesToExtractText {
            
            dispatchGroup.enter()
            
            extractText(from: image, completion: {text in
                if let text = text {
                    allTexts.append(text)
                }
                
                dispatchGroup.leave()
            })
            
        }
        
        dispatchGroup.notify(queue: .main,){
            self.activityIndicator.stopAnimating()
            
            self.titleLabel.isHidden = false
            self.extractedText.isHidden = false
            self.saveFileBtn.isHidden = false
            self.view.isUserInteractionEnabled = true
            
            self.extractedText.text = allTexts.joined(separator: "\n\n ---Next Image--- \n\n")
        }
    }
    
    
    func extractText(from image : UIImage, completion : @escaping (String?) -> Void){
        guard let cgImage = image.cgImage else {
            print("error from cgImage")
            completion(nil)
            return
        }
        
        let requestHandler = VNImageRequestHandler(cgImage: cgImage)
        
        let request = VNRecognizeTextRequest { (request, error) in
            if error != nil {
                print("error from vn recognize text")
                completion(nil)
                return
            }
            
            let observations = request.results as? [VNRecognizedTextObservation]
            
            let extractedText = observations?.compactMap{
                $0.topCandidates(1).first?.string
            }.joined(separator: "\n")
            
            completion(extractedText)
        }
        
        
        request.recognitionLevel = .accurate
        
        DispatchQueue.global(qos: .userInitiated).async{
            do {
                try requestHandler.perform([request])
            }
            catch let error {
                completion(nil)
                print(error.localizedDescription)
            }
        }
        
    }
    
    
    
    // keyboard
    
    @objc
    func dismissKeyboard(){
        view.endEditing(true)
    }
    
    @objc
    func keyboardWillShow(notification : Notification){
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {return}
        
        let keyboardHeight = keyboardFrame.size.height
        
        self.scrollview.contentInset.bottom = keyboardHeight + 20
        self.scrollview.verticalScrollIndicatorInsets.bottom = keyboardHeight + 20
    }
    
    @objc
    func keyboardWillHide(notification : Notification){
        self.scrollview.contentInset.bottom = 0
        self.scrollview.verticalScrollIndicatorInsets.bottom = 0
    }
    
    
}

//
//  ExtractTextViewController.swift
//  ImageScannertoTextPdf
//
//  Created by haroon on 25/07/2025.
//

import UIKit
import Vision

class ExtractTextViewController: UIViewController {
    
    var imageToExtractText : UIImage?
    
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var extractedText: UITextView!
    
    @IBOutlet weak var saveFileBtn: UIButton!
    
    var activityIndicator : UIActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.view.isUserInteractionEnabled = false
        titleLabel.isHidden = true
        extractedText.isHidden = true
        saveFileBtn.isHidden = true
        
        activityIndicator = UIActivityIndicatorView()
        
        activityIndicator?.style = .large
        activityIndicator?.center = view.center
        activityIndicator?.hidesWhenStopped = true
        self.view.addSubview(activityIndicator)
        
        extractTextFromImage()
    }
    
    
    @IBAction func saveFileBtnAction(_ sender: Any) {
    }
    
    
    func extractTextFromImage(){
        guard let image = imageToExtractText else {
            return
        }
        
        self.activityIndicator.startAnimating()
        
        extractText(from: image, completion: {text in
            
            DispatchQueue.main.async {
                self.extractedText.text = text ?? ""
                
                self.activityIndicator.stopAnimating()
                
                self.titleLabel.isHidden = false
                self.extractedText.isHidden = false
                self.saveFileBtn.isHidden = false
                self.view.isUserInteractionEnabled = true
            }
                
        })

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
    
}

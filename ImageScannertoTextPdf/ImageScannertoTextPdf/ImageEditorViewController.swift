//
//  ImageEditorViewController.swift
//  ImageScannertoTextPdf
//
//  Created by haroon on 25/07/2025.
//

import UIKit
import CropViewController
import Vision


class ImageEditorViewController: UIViewController, CropViewControllerDelegate {
    
    @IBOutlet weak var selectedImage: UIImageView!
    
    var ImageToEdit : UIImage?
    var imageIndex : Int?
    
    @IBOutlet weak var cropBtn: UIButton!
    
    @IBOutlet weak var rotateBtn: UIButton!
    
    @IBOutlet weak var extractTextBtn: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Edit your Image"
        // Do any additional setup after loading the view.
        
        selectedImage.image = ImageToEdit
        selectedImage.layer.cornerRadius = 10
    }
    
    
    @IBAction func cropBtnAction(_ sender: Any) {
        cropImage()
    }
    
    
    @IBAction func rotateBtnAction(_ sender: Any) {
        rotateImage()
    }
    
    
    @IBAction func ExtractTextBtnAction(_ sender: Any) {
        extractTextFromImage()
    }
    
    
    
    // crop
    
    func cropImage(){
        guard let image = ImageToEdit else {return}
        let cropVC = CropViewController(image: image)
        
        cropVC.delegate = self
        
        // hide rotate buttons
        cropVC.rotateButtonsHidden = true
        cropVC.rotateClockwiseButtonHidden = true
        
        present(cropVC,animated: true)
    }
    
    
    // rotate
    
    func rotateImage(){
        guard let image = ImageToEdit else {return}
        
        let cropVC = CropViewController(image: image)
        cropVC.delegate = self
        
        // Disable cropping box
        cropVC.aspectRatioLockEnabled = true
        cropVC.resetAspectRatioEnabled = false
        cropVC.aspectRatioPickerButtonHidden = true
        
        // Hide crop box
        cropVC.cropView.cropBoxResizeEnabled = false
        cropVC.toolbar.clampButtonHidden = true
        cropVC.toolbar.resetButtonHidden = true
        cropVC.cropView.gridOverlayView.isHidden = true
        cropVC.cropView.gridOverlayHidden = true
        
        present(cropVC,animated: true)
    }
    
    func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        
        self.ImageToEdit = image
        self.selectedImage.image = image
        
        cropViewController.dismiss(animated: true)
        
        let userInfo : [String : Any] = [
            "image" : image,
            "imageIndex" : self.imageIndex ?? 0
        ]
        
        NotificationCenter.default.post(name: .ImageCropped, object: nil, userInfo: userInfo)
        
        self.navigationController?.popToRootViewController(animated: true)
    }
    
    
    func cropViewController(_ cropViewController: CropViewController, didFinishCancelled cancelled: Bool) {
        cropViewController.dismiss(animated: true)
    }
    
    
    
    // text extraction
    
    func extractTextFromImage(){
        guard let image = ImageToEdit else {return}
        
        let extractTextVC = self.storyboard?.instantiateViewController(withIdentifier: "ExtractTextViewController") as! ExtractTextViewController
        
        extractTextVC.imagesToExtractText = [image]
        
        self.navigationController?.pushViewController(extractTextVC, animated: true)
    }
    
    

}

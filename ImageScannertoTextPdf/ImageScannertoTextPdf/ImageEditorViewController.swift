//
//  ImageEditorViewController.swift
//  ImageScannertoTextPdf
//
//  Created by haroon on 25/07/2025.
//

import UIKit
import CropViewController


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
    }
    
    
    @IBAction func cropBtnAction(_ sender: Any) {
        cropImage()
    }
    
    
    @IBAction func rotateBtnAction(_ sender: Any) {
    }
    
    
    @IBAction func ExtractTextBtnAction(_ sender: Any) {
    }
    
    
    
    // crop
    
    func cropImage(){
        guard let image = ImageToEdit else {return}
        let cropVC = CropViewController(image: image)
        
        cropVC.delegate = self
        
        present(cropVC,animated: true)
    }
    
    func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        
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

}

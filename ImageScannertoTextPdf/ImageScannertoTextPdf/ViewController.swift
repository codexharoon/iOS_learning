//
//  ViewController.swift
//  ImageScannertoTextPdf
//
//  Created by haroon on 24/07/2025.
//

import UIKit
import SideMenu
import PhotosUI
import Vision
import VisionKit

class ViewController: UIViewController, SideMenuNavigationControllerDelegate, UINavigationControllerDelegate,UICollectionViewDelegate,UICollectionViewDataSource , PHPickerViewControllerDelegate, UIImagePickerControllerDelegate,VNDocumentCameraViewControllerDelegate {

    var sideMenu : SideMenuNavigationController?
    
    @IBOutlet weak var sideMenuBtn: UIButton!
    @IBOutlet weak var takePhotosBtn: UIButton!
    @IBOutlet weak var ScanDocumentBtn: UIButton!
    @IBOutlet weak var SelectImagesBtn: UIButton!
    @IBOutlet weak var imageInfoLabel: UILabel!
    @IBOutlet weak var collectionview: UICollectionView!
    @IBOutlet weak var saveTxtBtn: UIButton!
    @IBOutlet weak var savePdfBtn: UIButton!
    
    var selectedImages : [UIImage] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        title = "Home"
        
        let menu = self.storyboard?.instantiateViewController(withIdentifier: "SideMenuNavigationController") as! SideMenuNavigationController
        
        menu.delegate = self
        
        sideMenu = menu
        sideMenu?.leftSide = true
        
        SideMenuManager.default.leftMenuNavigationController = menu
        SideMenuManager.default.addPanGestureToPresent(toView: self.view)
        SideMenuManager.default.addScreenEdgePanGesturesToPresent(toView: self.view,forMenu: .left)
        
        
        // image info label
        
        imageInfoLabel.isHidden = true
        
        
        //collection view
        collectionview.delegate = self
        collectionview.dataSource = self
        
        collectionview.showsHorizontalScrollIndicator = false
        
        
        // croped image
        NotificationCenter.default.addObserver(self, selector: #selector(handleCroppedImage), name: .ImageCropped, object: nil)
        
        
        // save txt and pdf btns
        self.saveTxtBtn.isEnabled = false
        self.savePdfBtn.isEnabled = false
    }
    
    
    @IBAction func sideMenuBtnAction(_ sender: UIButton) {
        present(sideMenu!, animated: true)
    }
    
    func sideMenuDidAppear(menu: SideMenuNavigationController, animated: Bool) {
//        sideMenuBtn.isHidden = true
        
        UIView.transition(with: sideMenuBtn, duration: 0.3,options: .transitionCrossDissolve, animations: {
            self.sideMenuBtn.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        })
        
    }
    
    func sideMenuDidDisappear(menu: SideMenuNavigationController, animated: Bool) {
//        sideMenuBtn.isHidden = false
        
        UIView.transition(with: sideMenuBtn, duration: 0.3, animations: {
            self.sideMenuBtn.setImage(UIImage(systemName: "line.3.horizontal"), for: .normal)
        })
        
    }
    
    // take photos btn
    
    @IBAction func takePhotosBtnAction(_ sender: Any) {
        let imagePicker = UIImagePickerController()
        
        imagePicker.sourceType = .camera
        imagePicker.delegate = self
        imagePicker.allowsEditing = false
        
        present(imagePicker,animated: true)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
    
        if let ogImage = info[.originalImage] as? UIImage {
            
            DispatchQueue.main.async {
                self.selectedImages.append(ogImage)
                self.collectionview.reloadData()
                
                self.imageInfoLabel.isHidden = self.selectedImages.isEmpty
                self.saveTxtBtn.isEnabled = self.selectedImages.isEmpty ? false : true
                self.savePdfBtn.isEnabled = self.selectedImages.isEmpty ? false : true
            }
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
    
    
    // scan document btn
    
    @IBAction func scanDocumentBtnAction(_ sender: Any) {
        guard VNDocumentCameraViewController.isSupported else {
            print("Document sacanning not supported")
            return
        }
        
        let docCamVC = VNDocumentCameraViewController()
        docCamVC.delegate = self
        
        present(docCamVC,animated: true)
    }
    
    func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
        controller.dismiss(animated: true)
        
        for i in 0..<scan.pageCount{
            let image = scan.imageOfPage(at: i)
            
            DispatchQueue.main.async {
                self.selectedImages.append(image)
                self.collectionview.reloadData()
                
                self.imageInfoLabel.isHidden = self.selectedImages.isEmpty
                self.saveTxtBtn.isEnabled = self.selectedImages.isEmpty ? false : true
                self.savePdfBtn.isEnabled = self.selectedImages.isEmpty ? false : true
            }
        }
    }
    
    func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
        controller.dismiss(animated: true)
    }
    
    func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: any Error) {
        print(error.localizedDescription)
        controller.dismiss(animated: true)
    }
    
    
    // select multiple images from gallery btn
    
    @IBAction func selectImagesBtnActions(_ sender: Any) {
        var config = PHPickerConfiguration()
        config.selectionLimit = 10
        config.filter = .images
    
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        
        present(picker,animated: true)
    }
    
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        
        for result in results {
            
            if result.itemProvider.canLoadObject(ofClass: UIImage.self){
                
                result.itemProvider.loadObject(ofClass: UIImage.self, completionHandler: {[weak self] reading , error in
                        
                    if let image = reading as? UIImage {
                        DispatchQueue.main.async {
                            self?.selectedImages.append(image)
                            self?.collectionview.reloadData()
                            
                            self?.imageInfoLabel.isHidden = self?.selectedImages.isEmpty ?? true
                            self?.saveTxtBtn.isEnabled = self?.selectedImages.isEmpty ?? true ? false : true
                            self?.savePdfBtn.isEnabled = self?.selectedImages.isEmpty ?? true ? false : true
                        }
                    }
                })
            }
        }
    }
    
    
    // image collection view
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        self.selectedImages.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath) as! ImageCollectionViewCell
        
        cell.imageview.image = self.selectedImages[indexPath.item]
        cell.imageview.layer.cornerRadius = 8
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let image = self.selectedImages[indexPath.item]
        
        let imageEditorVC = self.storyboard?.instantiateViewController(withIdentifier: "ImageEditorViewController") as! ImageEditorViewController
        
        imageEditorVC.ImageToEdit = image
        imageEditorVC.imageIndex = indexPath.item
        
        self.navigationController?.pushViewController(imageEditorVC, animated: true)
    }
    
    
    
    
    // cropped image
    
    @objc
    func handleCroppedImage(notification: Notification ){
        let userInfo = notification.userInfo as! [String: Any]
        
        let index = userInfo["imageIndex"] as! Int
        let image = userInfo["image"] as! UIImage
        
        DispatchQueue.main.async {
            self.selectedImages[index] = image
            self.collectionview.reloadData()
        }
    }
    
    
    // save txt file
    
    
    @IBAction func saveTxtBtnACtion(_ sender: Any) {
        let extractTextVC = self.storyboard?.instantiateViewController(withIdentifier: "ExtractTextViewController") as! ExtractTextViewController
        
        extractTextVC.imagesToExtractText = self.selectedImages
        
        navigationController?.pushViewController(extractTextVC, animated: true)
    }
    
    // save pdf file
    
    
    @IBAction func savePdfBtnACtion(_ sender: Any) {
        
        self.createPdf(from: self.selectedImages,completion: {_ in})
        
        let alert = UIAlertController(title: "Saved", message: "PDF file has been saved!", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        
        present(alert,animated: true)
    }
    
    
    func createPdf(from images : [UIImage], completion : @escaping (URL?) -> Void){
        let fileManager = FileManager.default
        guard let docDir = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {return}
        
        let filename = "ScannedPdf_\(Date().timeIntervalSince1970).pdf"
        let pdfUrl = docDir.appendingPathComponent(filename)
        
        UIGraphicsBeginPDFContextToFile(pdfUrl.path, .zero, nil)
        
        for image in self.selectedImages {
            UIGraphicsBeginPDFPageWithInfo(CGRect(origin: .zero, size: image.size), nil)
            
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
        
        UIGraphicsEndPDFContext()
        
        completion(pdfUrl)
    }
    
    
    deinit{
        NotificationCenter.default.removeObserver(self)
    }
}


//
//  ViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 09/08/2025.
//

import UIKit
import Vision
import VisionKit

class ViewController: UIViewController, VNDocumentCameraViewControllerDelegate {
    
    
    @IBOutlet weak var frontImageView: UIImageView!
    @IBOutlet weak var backImageView: UIImageView!
    
    var isCapturingFront = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }
    
    
    
    @IBAction func captureFrontBtn(_ sender: Any) {
        isCapturingFront = true
        presentScanner()
    }
    
    
    @IBAction func captureBackBtn(_ sender: Any) {
        isCapturingFront = false
        presentScanner()
    }
    
    
    func presentScanner(){
        guard VNDocumentCameraViewController.isSupported else {
            print("Camera not supported")
            return
        }
        
        let scanner = VNDocumentCameraViewController()
        scanner.delegate = self
        
        present(scanner,animated: true)
    }
    
    func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
        controller.dismiss(animated: true)
        
        if scan.pageCount > 0 {
            let image = scan.imageOfPage(at: 0)
            
            DispatchQueue.main.async{
                if self.isCapturingFront{
                    self.frontImageView.image = image
                }
                else {
                    self.backImageView.image = image
                }
            }
        }
    }
    
    func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
        controller.dismiss(animated: true)
    }
    
    func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: any Error) {
        print("vn doc scanner failed",error.localizedDescription)
    }
    
    
}


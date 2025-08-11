//
//  CoinScannerViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 11/08/2025.
//

import UIKit
import AVFoundation
import Vision

class CoinScannerViewController: UIViewController, AVCaptureVideoDataOutputSampleBufferDelegate, AVCapturePhotoCaptureDelegate {

    @IBOutlet weak var cameraView: UIView!
    @IBOutlet weak var circleOverlay:
    UIImageView!
    
    @IBOutlet weak var frontImageView: UIImageView!
    @IBOutlet weak var backImageView: UIImageView!
    
    let session = AVCaptureSession()
    let photoOutput = AVCapturePhotoOutput()
    var captureStage = "obverse"
    
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if !session.isRunning{
            DispatchQueue.global(qos: .userInitiated).async {
                self.session.startRunning()
            }
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(orientationChanged), name: UIDevice.orientationDidChangeNotification, object: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        setupCamera()
        drawCircleOverlay()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        if let previewLayer = cameraView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
            previewLayer.frame = cameraView.bounds
        }
    }
    
    
    // camera setup
    
    func setupCamera(){
        session.beginConfiguration()
        session.sessionPreset = .high
        
        self.session.sessionPreset = .photo
        
        guard let camera = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: camera) else {return}
        
        if session.canAddInput(input){
            session.addInput(input)
        }
        
        if session.canAddOutput(photoOutput){
//            session.canAddOutput(photoOutput)
            session.addOutput(photoOutput)
        }
        
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.frame = cameraView.bounds
        previewLayer.videoGravity = .resizeAspectFill
//        previewLayer.connection?.videoOrientation = .portrait
        
        cameraView.layer.addSublayer(previewLayer)
        
        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoqueue"))
        
        if session.canAddOutput(videoOutput){
            session.addOutput(videoOutput)
        }
        
//        session.startRunning()
        session.commitConfiguration()
    }
    
    
    // circle overlay
    
    func drawCircleOverlay(){
        let circleLayer = CAShapeLayer()
        
        let radius : CGFloat = 150
        let center = CGPoint(x: circleOverlay.bounds.midX, y: circleOverlay.bounds.midY)
        let circlePath = UIBezierPath(arcCenter: center, radius: radius, startAngle: 0, endAngle: CGFloat.pi * 2, clockwise: true)
        
        circleLayer.path = circlePath.cgPath
        circleLayer.strokeColor = UIColor.red.cgColor
        circleLayer.lineWidth = 2
        circleLayer.fillColor = UIColor.clear.cgColor
        
        circleOverlay.layer.addSublayer(circleLayer)
    }
    
    
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {return}
        
        let request = VNDetectContoursRequest(completionHandler: { [weak self] request, error in
            
            if let results = request.results as? [VNContoursObservation]{
                for contour in results {
                    if let roundness = self?.checkIfCircle(contour: contour){
                        if roundness > 0.8 {
                            DispatchQueue.main.async {
//                                self?.autoCapture()
                            }
                        }
                    }
                }
            }
            
        })
        
        
        request.detectsDarkOnLight = true
        request.maximumImageDimension = 512
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer,options: [:])
        try? handler.perform([request])
        
    }
    
    func checkIfCircle(contour: VNContoursObservation) -> CGFloat{
//        guard let path = contour.normalizedPath else {return 0}
        let path = contour.normalizedPath
        let bounds = path.boundingBox
        
        let aspectRatio = bounds.width / bounds.height
        
        return min(aspectRatio,1/aspectRatio)
    }
    
    
    // capture photo
    
    func autoCapture(){
        
        guard let connection = photoOutput.connection(with: .video),
              connection.isEnabled else {
            print("no connection")
            return
        }
        
        let settings = AVCapturePhotoSettings()
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: (any Error)?) {
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else {return}
        
        
        if captureStage == "obverse"{
            frontImageView.image = image
        }else {
            backImageView.image = image
        }
    }
    

    
    // front btn action
    
    @IBAction func captureFrontBtnAction(_ sender: Any) {
        captureStage = "obverse"
        self.autoCapture()
    }
    
    // back btn action
    
    @IBAction func captureBackBtnAction(_ sender: Any) {
        captureStage = "reverse"
        self.autoCapture()
    }
    
    
    
    // change camera orientation
    
    func updatePreviewLayerOrientation(){
        guard let connection = (cameraView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer)?.connection else {return}
        
        if connection.isVideoOrientationSupported{
            switch UIDevice.current.orientation{
                case .landscapeLeft :
                    connection.videoOrientation = .landscapeRight // ipad camera is mirrored
                    
                case .landscapeRight :
                    connection.videoOrientation = .landscapeLeft
                
                case .portraitUpsideDown :
                    connection.videoOrientation = .portraitUpsideDown
                    
                default :
                    connection.videoOrientation = .portrait
            }
        }
    }
    
    
    @objc func orientationChanged(){
        updatePreviewLayerOrientation()
    }
    
    
}

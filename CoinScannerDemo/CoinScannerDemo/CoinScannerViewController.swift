//
//  CoinScannerViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 11/08/2025.
//

import UIKit
import AVFoundation
import Vision
import CoreML

class CoinScannerViewController: UIViewController, AVCaptureVideoDataOutputSampleBufferDelegate, AVCapturePhotoCaptureDelegate {

    @IBOutlet weak var nextBtn: UIButton!
    
    @IBOutlet weak var cameraView: UIView!
    @IBOutlet weak var circleOverlay:
    UIImageView!
    
    @IBOutlet weak var frontImageView: UIImageView!
    @IBOutlet weak var backImageView: UIImageView!
    
    let session = AVCaptureSession()
    let photoOutput = AVCapturePhotoOutput()
    var captureStage = "obverse"
    
    var model : VNCoreMLModel!
    
    var lastDetectedCircleFrame : CGRect?
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if !session.isRunning{
            DispatchQueue.global(qos: .userInitiated).async {
                self.session.startRunning()
            }
        }
        
//        NotificationCenter.default.addObserver(self, selector: #selector(orientationChanged), name: UIDevice.orientationDidChangeNotification, object: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        setupCamera()
//        drawCircleOverlay()
        setupCoinDetectionMini()
//        setupCoinDetectionModel()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        if let previewLayer = cameraView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
            previewLayer.frame = cameraView.bounds
        }
    }
    
    
    // setup ML model
    
    func setupCoinDetectionMini(){
        let config = MLModelConfiguration()
        
        do {
            model = try VNCoreMLModel(for: CoinDetectionMini(configuration: config).model)
        }
        catch let error {
            print("mini model error",error.localizedDescription)
        }
    }
    
    
    func setupCoinDetectionModel(){
        let config = MLModelConfiguration()
        
        do{
            model = try VNCoreMLModel(for: CoinDetectionModel(configuration: config).model)
        }
        catch let error{
            print("model error",error.localizedDescription)
        }
    }
    
    
    // camera setup
    
    func setupCamera(){
        session.beginConfiguration()
//        session.sessionPreset = .high
        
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
        
        previewLayer.connection?.videoOrientation = .portrait
        
        cameraView.layer.addSublayer(previewLayer)
        
        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoqueue"))
        
        if let connection = videoOutput.connection(with: .video) {
            if connection.isVideoMirroringSupported {
                connection.isVideoMirrored = false
            }
            connection.videoOrientation = .portrait
        }

        
        if session.canAddOutput(videoOutput){
            session.addOutput(videoOutput)
        }
        
//        session.startRunning()
        session.commitConfiguration()
    }
    
    
    // circle overlay
    
//    func drawCircleOverlay(){
//        let circleLayer = CAShapeLayer()
//        
//        let radius : CGFloat = 150
//        let center = CGPoint(x: circleOverlay.bounds.midX, y: circleOverlay.bounds.midY)
//        let circlePath = UIBezierPath(arcCenter: center, radius: radius, startAngle: 0, endAngle: CGFloat.pi * 2, clockwise: true)
//        
//        circleLayer.path = circlePath.cgPath
//        circleLayer.strokeColor = UIColor.red.cgColor
//        circleLayer.lineWidth = 2
//        circleLayer.fillColor = UIColor.clear.cgColor
//        
//        circleOverlay.layer.addSublayer(circleLayer)
//    }
    
    
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {return}
        
        let request = VNCoreMLRequest(model: model, completionHandler: {request , error in
            
            guard let results = request.results as? [VNRecognizedObjectObservation] else {return}
            
            let coinObservations = results.filter {
                    guard let topLabel = $0.labels.first else { return false }
                print(topLabel)
                    return topLabel.identifier.lowercased() == "coin" && topLabel.confidence > 0.9
                }
            
//            print(coinObservations)
            
            DispatchQueue.main.async {
//                self.drawBoundingBoxes(for: results)
                self.drawBoundingCircles(for: coinObservations)
            }
            
        })
        
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer,orientation: .up,options: [:])
        
        do {
            try handler.perform([request])
        }
        catch let error {
            print("request handler error",error)
        }
        
        
    }
    
    
    // draw circle over the coin
    
    func drawBoundingCircles(for observations : [VNRecognizedObjectObservation]){
        cameraView.layer.sublayers?.removeAll(where: {$0.name == "BoundingCircle"})
        
        for obs in observations {
            let boundingBox = obs.boundingBox
            
            print(obs.labels)
            
            guard let previewLayer = cameraView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer else {return}
            
            // Use layerRectConverted to handle coordinate system properly
            var rect = previewLayer.layerRectConverted(fromMetadataOutputRect: boundingBox)
            
            // Fix X-axis mirroring issue - flip the X coordinate
            rect.origin.x = cameraView.bounds.width - rect.origin.x - rect.width
            
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let radius = (min(rect.width, rect.height) / 2) * 1.3
            
            // Create circle path with center at (0,0) relative to the circle layer
            let circlePath = UIBezierPath(
                arcCenter: CGPoint(x: radius, y: radius),
                radius: radius,
                startAngle: 0,
                endAngle: CGFloat.pi * 2,
                clockwise: true
            )
            
            let circleLayer = CAShapeLayer()
            circleLayer.name = "BoundingCircle"
            circleLayer.path = circlePath.cgPath
            circleLayer.strokeColor = UIColor.yellow.cgColor
            circleLayer.fillColor = UIColor.clear.cgColor
            circleLayer.lineWidth = 3
            
            // Position the circle layer
            circleLayer.frame = CGRect(
                x: center.x - radius,
                y: center.y - radius,
                width: radius * 2,
                height: radius * 2
            )
            
            self.lastDetectedCircleFrame = circleLayer.frame
            
            cameraView.layer.addSublayer(circleLayer)
        }
    }
    
    
    
    // capture photo on button tap
    
    func autoCapture(){
        
        guard let connection = photoOutput.connection(with: .video),
              connection.isEnabled else {
            print("no connection")
            return
        }
        
        connection.videoOrientation = .portrait
        
//        switch UIDevice.current.orientation{
//            case .landscapeLeft:
//                connection.videoOrientation = .landscapeRight
//                
//            case .landscapeRight:
//                connection.videoOrientation = .landscapeLeft
//                
//            case .portraitUpsideDown:
//                connection.videoOrientation = .portraitUpsideDown
//                
//            case .portrait :
//                connection.videoOrientation = .portrait
//            
//            default:
//                connection.videoOrientation = .portrait
//        }
        
        let settings = AVCapturePhotoSettings()
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    
    // process photo after capture
    
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: (any Error)?) {
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data),
              let cgImage = image.cgImage,
              let circleFrame = self.lastDetectedCircleFrame,
              let previewLayer = cameraView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer
        else { return }

        // 1. Convert the drawn circle rect (layer coords) → normalized metadata coords
        let normalizedRect = previewLayer.metadataOutputRectConverted(fromLayerRect: circleFrame)

        // 2. Map normalized rect → actual image pixel coordinates
        let imageWidth = CGFloat(cgImage.width)
        let imageHeight = CGFloat(cgImage.height)
        
        let cropRect = CGRect(
            x: normalizedRect.origin.x * imageWidth,
            y: normalizedRect.origin.y * imageHeight,
            width: normalizedRect.size.width * imageWidth,
            height: normalizedRect.size.height * imageHeight
        )

        // 3. Crop
        guard let croppedCG = cgImage.cropping(to: cropRect) else { return }
        let croppedImage = UIImage(cgImage: croppedCG, scale: image.scale, orientation: image.imageOrientation)

        // 4. Show result
        if captureStage == "obverse" {
            frontImageView.image = croppedImage
        } else {
            backImageView.image = croppedImage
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
    
    
    // next btn action
    
    
    @IBAction func nextBtnAction(_ sender: Any) {
        
        if let frontImage = frontImageView.image,
           let backImage = backImageView.image{
            
            guard let mergedImage = self.mergeImagesSideBySide(frontImage: frontImage, backImage: backImage) else {return}
            
            let analyzeCoinVC = storyboard?.instantiateViewController(withIdentifier: "AnalyzeCoinViewController") as! AnalyzeCoinViewController
            
            analyzeCoinVC.mergedImage = mergedImage
            
            self.present(analyzeCoinVC,animated: true)
            
        }
    }
    
    
    
    // merge front and back image
    
    func mergeImagesSideBySide(frontImage : UIImage, backImage : UIImage, sapcing : CGFloat = 10) -> UIImage?{
        let totalWidth = frontImage.size.width + backImage.size.width + sapcing
        let maxHeight = max(frontImage.size.height, backImage.size.height)
        
        let size = CGSize(width: totalWidth, height: maxHeight)
        
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        
        frontImage.draw(in: CGRect(
            x: 0,
            y: (maxHeight - frontImage.size.height) / 2,
            width: frontImage.size.width,
            height: frontImage.size.height)
        )
        
        backImage.draw(in: CGRect(
            x: frontImage.size.width + sapcing,
            y: (maxHeight - backImage.size.height) / 2,
            width: backImage.size.width,
            height: backImage.size.height)
        )
        
        let mergedImage = UIGraphicsGetImageFromCurrentImageContext()
        
        UIGraphicsEndImageContext()
        
        return mergedImage
    }
    
    
    
    // change camera orientation acc to screen orientation
    
//    func updatePreviewLayerOrientation(){
//        guard let connection = (cameraView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer)?.connection else {return}
//        
//        if connection.isVideoOrientationSupported{
//            switch UIDevice.current.orientation{
//                case .landscapeLeft :
//                    connection.videoOrientation = .landscapeRight // ipad camera is mirrored
//                    
//                case .landscapeRight :
//                    connection.videoOrientation = .landscapeLeft
//                
//                case .portraitUpsideDown :
//                    connection.videoOrientation = .portraitUpsideDown
//                    
//                default :
//                    connection.videoOrientation = .portrait
//            }
//        }
//    }
//    
//    
//    @objc func orientationChanged(){
//        updatePreviewLayerOrientation()
//    }
    
    
}

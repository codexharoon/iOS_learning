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
import Alamofire

class CoinScannerViewController: UIViewController, AVCaptureVideoDataOutputSampleBufferDelegate, AVCapturePhotoCaptureDelegate {
    
    @IBOutlet weak var topView: UIView!
    
    @IBOutlet weak var backBtn: UIButton!
    
    @IBOutlet weak var nextBtn: UIButton!
    
    @IBOutlet weak var cameraView: UIView!
//    @IBOutlet weak var circleOverlay:
//    UIImageView!
    
    @IBOutlet weak var frontImageView: UIImageView!
    @IBOutlet weak var backImageView: UIImageView!
    
    var frontImage : UIImage?
    var backImage : UIImage?
    
    let session = AVCaptureSession()
    let photoOutput = AVCapturePhotoOutput()
    var captureStage = "obverse"
    
    var model : VNCoreMLModel!
    
    var lastDetectedCircleFrame : CGRect?
    
    @IBOutlet weak var captureBtn: UIButton!
    
    @IBOutlet weak var resetBtn: UIButton!
    
    @IBOutlet weak var cameraBtnView: UIView!
    
//    var frontImageRemoveBtn: UIButton!
//    var backImageRemoveBtn: UIButton!
    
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
        
        // top view
        
        self.topView.layer.cornerRadius = 25
        self.topView.layer.maskedCorners = [
            .layerMinXMaxYCorner,
            .layerMaxXMaxYCorner
        ]
        
        setupCamera()
//        drawCircleOverlay()
        setupCoinDetectionMini()
//        setupCoinDetectionModel()
        
        
        // camera btn view
        
//        self.cameraBtnView.clipsToBounds = true
        self.cameraBtnView.layer.cornerRadius = 35
        self.cameraBtnView.layer.maskedCorners = [
            .layerMinXMinYCorner,
            .layerMaxXMinYCorner
        ]
        
        
        // capture btn
        
        self.captureBtn.layer.cornerRadius = self.captureBtn.frame.height / 2
        self.captureBtn.layer.masksToBounds = true
        
        
        // next btn
        
        self.nextBtn.layer.borderColor = UIColor.button.cgColor
        self.nextBtn.layer.borderWidth = 3
        self.nextBtn.layer.cornerRadius = self.nextBtn.frame.height / 2
        self.nextBtn.layer.masksToBounds = true
    
        
        // reset btn
        
        self.resetBtn.layer.borderColor = #colorLiteral(red: 1, green: 0.7176470588, blue: 0.01176470588, alpha: 1)
        self.resetBtn.layer.borderWidth = 3
        self.resetBtn.layer.cornerRadius = self.resetBtn.frame.height / 2
        self.resetBtn.layer.masksToBounds = true
        
        
        // image selectable
        
//        self.frontImageView.layer.cornerRadius = self.frontImageView.frame.height / 2
//        self.frontImageView.clipsToBounds = true
//        self.backImageView.layer.cornerRadius = self.backImageView.frame.height / 2
//        self.backImageView.clipsToBounds = true
        
        let frontImageTap = UITapGestureRecognizer(target: self, action: #selector(handleFrontImageTap))
        
        frontImageView.addGestureRecognizer(frontImageTap)
        frontImageView.isUserInteractionEnabled = true
        
        
        let backImageTap = UITapGestureRecognizer(target: self, action: #selector(handleBackImageTap))
        
        backImageView.addGestureRecognizer(backImageTap)
        backImageView.isUserInteractionEnabled = true
        
        self.selectFrontImage()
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
            frontImage = croppedImage
            
            self.selectBackImage()
        } else {
            backImageView.image = croppedImage
            backImage = croppedImage
            
            self.selectFrontImage()
        }
    }
    
    
    // capture btn
    
    
    @IBAction func captureBtnAction(_ sender: Any) {
        self.autoCapture()
    }
    
    
    
    // merge front and back image
    
    func mergeImagesSideBySide(frontImage : UIImage, backImage : UIImage, sapcing : CGFloat = 10) -> UIImage?{
        let totalWidth = frontImage.size.width + backImage.size.width + sapcing
        let minHeight = min(frontImage.size.height, backImage.size.height)
        
        let size = CGSize(width: totalWidth, height: minHeight)
        
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        
        frontImage.draw(in: CGRect(
            x: 0,
            y: 0,
            width: frontImage.size.width,
            height: frontImage.size.height)
        )
        
        backImage.draw(in: CGRect(
            x: frontImage.size.width + sapcing,
            y: 0,
            width: backImage.size.width,
            height: backImage.size.height)
        )
        
        let mergedImage = UIGraphicsGetImageFromCurrentImageContext()
        
        UIGraphicsEndImageContext()
        
        return mergedImage
    }
    
    
    // reset btn
    
    
    @IBAction func resetBtnAction(_ sender: Any) {
        self.frontImageView.image = UIImage(named: "Group 50.png")
        self.backImageView.image = UIImage(named: "Group 48.png")
        
        self.selectFrontImage()
    }
    
    
    // handle image select tap
    
    @objc func handleFrontImageTap(){
        self.selectFrontImage()
    }
    
    @objc func handleBackImageTap(){
        self.selectBackImage()
    }
    
    
    func selectFrontImage(){
        DispatchQueue.main.async{
            self.frontImageView.layer.borderColor = UIColor.button.cgColor
            self.frontImageView.layer.borderWidth = 3
            self.frontImageView.layer.cornerRadius = self.frontImageView.frame.height / 2
            
            self.captureStage = "obverse"
            
            self.backImageView.layer.borderColor = UIColor.clear.cgColor
            self.backImageView.layer.borderWidth = 0
            self.backImageView.layer.cornerRadius = self.frontImageView.frame.height / 2
        }
    }
    
    
    func selectBackImage(){
        DispatchQueue.main.async{
            self.backImageView.layer.borderColor = UIColor.button.cgColor
            self.backImageView.layer.borderWidth = 3
            self.backImageView.layer.cornerRadius = self.backImageView.frame.height / 2
            self.backImageView.layer.masksToBounds = true
            
            self.captureStage = "reverse"
            
            self.frontImageView.layer.borderColor = UIColor.clear.cgColor
            self.frontImageView.layer.borderWidth = 0
            self.frontImageView.layer.cornerRadius = self.frontImageView.frame.height / 2
        }
    }
    
    
    
    // back btn
    
    @IBAction func backBtnAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    
    
    // next btn action
    
    
    @IBAction func nextBtnAction(_ sender: Any) {
        if let frontImage = self.frontImage,
           let backImage = self.backImage{
            
            guard let mergedImage = self.mergeImagesSideBySide(frontImage: frontImage, backImage: backImage) else {return}
            
            let count = UserDefaults.standard.integer(forKey: UserDefKeys.coinScanCount)
            
            if isPremiumUser() {
                self.getCoinData(image: mergedImage)
            }else{
                if count < 2 {
                    self.getCoinData(image: mergedImage)
                }
                else {
                    self.showProVC()
                }
            }
        }
    }
    
    
    
    
    // api call
    
    func getCoinData(image : UIImage){
        
        DispatchQueue.main.async {
            self.showBlurLoading()
        }
        
        let url = "https://api-uqm7bmjpbq-uc.a.run.app/coin/analyze-coin"
        
        guard let imageData = image.jpegData(compressionQuality: 0.4) else {
            print("no image data")
            return
        }
        
        AF.upload(multipartFormData: {formData in
            formData.append(imageData, withName: "image",fileName: "coin.jpeg",mimeType: "image/jpeg")
            
        }, to: url)
        .validate(statusCode: 200..<300)
        .responseDecodable(of : Either<AnalyzeCoinModel,AnalyzeCoinFailureModel>.self){
            response in
            
            self.removeBlurLoading()
            
            switch response.result {
                case .success(let result):
                
                // save free scan in userDeafult
                let count = UserDefaults.standard.integer(forKey: UserDefKeys.coinScanCount)
                UserDefaults.standard.set(count+1, forKey: UserDefKeys.coinScanCount)
                
                    if let analyzeCoinResult = result.asFirst{
                        
                        if analyzeCoinResult.success{
                            print(analyzeCoinResult)
                            
                            let compressedImageData = image.jpegData(compressionQuality: 0.8)
                            let compressedImage = UIImage(data: compressedImageData!)
                            
                            NotificationCenter.default.post(name: .coinScanner, object: nil, userInfo: [
                                "image" : compressedImage!,
                                "coinData" : analyzeCoinResult
                            ])
                            
                            self.dismiss(animated: true)
                            
                        }
                        else {
                            DispatchQueue.main.async {
                                self.showAlert()
                            }
                        }
                    }
                    else if let analyzeCoinFailureModelResult = result.asSecond{
                        
                        if analyzeCoinFailureModelResult.success{
                            print(analyzeCoinFailureModelResult)
                            
                            DispatchQueue.main.async{
                                self.showAlert(mesage: analyzeCoinFailureModelResult.analysis.rawResponse)
                            }
                        }
                        else {
                            DispatchQueue.main.async {
                                self.showAlert()
                            }
                        }
                    }
                
                case .failure(let error):
                    if let urlError = error.underlyingError as? URLError{
                        switch urlError.code {
                        case .notConnectedToInternet:
                            DispatchQueue.main.async {
                                self.showAlert(title: "No Internet",mesage: "Check your internet connection!")
                            }
                        
                        case .timedOut:
                            DispatchQueue.main.async{
                                self.showAlert(title: "Request Timeout",mesage: "Check your internet connection!")
                            }
                        
                        case .cannotFindHost, .cannotConnectToHost:
                            DispatchQueue.main.async{
                                self.showAlert(title: "Host unreachable",mesage: "Something went wrong...")
                            }
                        
                        default:
                            print("error",error.localizedDescription)
                            DispatchQueue.main.async {
                                self.showAlert(title: "Something went wrong",mesage: "unable to reach to the server...")
                            }
                        }
                    }
                
                else if let httpStatusCode = response.response?.statusCode{
                    print(httpStatusCode)
                    switch httpStatusCode{
                    case 400:
                        DispatchQueue.main.async {
                            self.showAlert(mesage: "Bad Request")
                        }
                    case 401:
                        DispatchQueue.main.async {
                            self.showAlert(mesage: "Unauthorized attempt")
                        }
                    case 404:
                        DispatchQueue.main.async {
                            self.showAlert(mesage: "Not found")
                        }
                    case 500..<599:
                        DispatchQueue.main.async {
                            self.showAlert(mesage: "unable to reach to the server...")
                        }
                    default:
                        print(httpStatusCode)
                    }
                }
            }
            
        }
    }
    
    
    func showAlert(title : String = "Alert",mesage : String = "no coin related information found!"){
        let alert = UIAlertController(title: title, message: mesage, preferredStyle: .alert)
    
        alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: {_ in
//            self.dismiss(animated: true)
        }))
    
        self.present(alert,animated: true)
    
    }
    
    
    func showBlurLoading(){
        let blurEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        let blurEffectView = UIVisualEffectView(effect: blurEffect)
        
        blurEffectView.frame = self.view.bounds
        blurEffectView.autoresizingMask = [.flexibleWidth,.flexibleHeight]
        blurEffectView.tag = 999
        
        
        let activityIndicator = UIActivityIndicatorView()
        activityIndicator.color = .button
        activityIndicator.center = blurEffectView.contentView.center
        activityIndicator.style = .large
        activityIndicator.startAnimating()
        
        blurEffectView.contentView.addSubview(activityIndicator)
        
        self.view.addSubview(blurEffectView)
    }
    
    func removeBlurLoading(){
        if let blurView = self.view.viewWithTag(999){
            blurView.removeFromSuperview()
        }
    }
    
    
    // show pro vc
    
    func showProVC(){
        let ProViewController = self.storyboard?.instantiateViewController(withIdentifier: "ProViewController") as! ProViewController
        
        ProViewController.modalPresentationStyle = .fullScreen
        
        self.present(ProViewController, animated: true)
    }
    
    
    
//    func setupFrontImageRemoveButton(){
//        frontImageRemoveBtn = UIButton(type: .system)
//        
//        frontImageRemoveBtn.translatesAutoresizingMaskIntoConstraints = false
//        frontImageRemoveBtn.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
//        frontImageRemoveBtn.tintColor = .white
//        frontImageRemoveBtn.backgroundColor = .black.withAlphaComponent(0.6)
//        frontImageRemoveBtn.layer.cornerRadius = 10
//        frontImageRemoveBtn.addTarget(self, action: #selector(frontImageRemoveButtonTapped), for: .touchUpInside)
//        view.addSubview(frontImageRemoveBtn)
//        
//        
//        NSLayoutConstraint.activate([
//            frontImageRemoveBtn.widthAnchor.constraint(equalToConstant: 20),
//            frontImageRemoveBtn.heightAnchor.constraint(equalToConstant: 20),
//            frontImageRemoveBtn.topAnchor.constraint(equalTo: frontImageView.topAnchor, constant: 5),
//            frontImageRemoveBtn.trailingAnchor.constraint(equalTo: frontImageView.trailingAnchor, constant: -5)
//        ])
//    }
//    
//    @objc func frontImageRemoveButtonTapped(){
//        self.frontImageView.image = UIImage(named: "Group 50.png")
//        self.frontImageRemoveBtn.removeFromSuperview()
//    }
    
    
    
//    func setupBackIMageRemoveButton(){
//        backImageRemoveBtn = UIButton(type: .system)
//        
//        backImageRemoveBtn.translatesAutoresizingMaskIntoConstraints = false
//        backImageRemoveBtn.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
//        backImageRemoveBtn.tintColor = .white
//        backImageRemoveBtn.backgroundColor = .black.withAlphaComponent(0.6)
//        backImageView.layer.cornerRadius = 10
//        backImageRemoveBtn.addTarget(self, action: #selector(backImageRemoveButtonTapped), for: .touchUpInside)
//        view.addSubview(backImageRemoveBtn)
//        
//        
//        NSLayoutConstraint.activate([
//            backImageRemoveBtn.widthAnchor.constraint(equalToConstant: 20),
//            backImageRemoveBtn.heightAnchor.constraint(equalToConstant: 20),
//            backImageRemoveBtn.topAnchor.constraint(equalTo: backImageView.topAnchor, constant: 5),
//            backImageRemoveBtn.trailingAnchor.constraint(equalTo: backImageView.trailingAnchor, constant: -5)
//        ])
//    }
//    
//    @objc func backImageRemoveButtonTapped(){
//        self.backImageView.image = UIImage(named: "Group 48.png")
//        self.backImageRemoveBtn.removeFromSuperview()
//    }
    
    
    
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

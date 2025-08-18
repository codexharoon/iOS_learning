//
//  AnalyzeCoinViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 16/08/2025.
//

import UIKit

class AnalyzeCoinViewController: UIViewController {
    
    
    @IBOutlet weak var mergedImageView: UIImageView!
    
    var mergedImage : UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        self.mergedImageView.image = self.mergedImage
        
        
        // api call
        self.analyzeCoin()
    }
    
    
    // api call
    
    func analyzeCoin(){
        guard let url = URL(string: "https://api-uqm7bmjpbq-uc.a.run.app/coin/analyze-coin") else{
                print("url error")
            return
        }
        
        guard let imageData = self.mergedImage?.jpegData(compressionQuality: 0.4) else {return}
        
        var request = URLRequest(url : url)
        request.httpMethod = "POST"
        
        let boundary = "Boundary-\(UUID().uuidString)"
        
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        
        var body = Data()
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"coin.jpeg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let err = error {
                print("api error",err.localizedDescription)
            }
            
            if let httpRes = response as? HTTPURLResponse{
                print("status code: ",httpRes.statusCode)
            }
            
            guard let data = data else {return}
            
            let decoder = JSONDecoder()
            
            if let analyzeCoinResult = try? decoder.decode(AnalyzeCoinModel.self, from: data){
            
                if analyzeCoinResult.success{
                    print(analyzeCoinResult)
                    
                    DispatchQueue.main.async {
                        self.showAlert(title: analyzeCoinResult.analysis.country,mesage: analyzeCoinResult.analysis.coinType)
                    }
                }
                else {
                    DispatchQueue.main.async {
                        self.showAlert()
                    }
                }
                
            }
            else if let analyzeCoinFailureResult = try? decoder.decode(AnalyzeCoinFailureModel.self, from: data){
                
                if analyzeCoinFailureResult.success{
                    print(analyzeCoinFailureResult)
                    
                    DispatchQueue.main.async{
                        self.showAlert(mesage: analyzeCoinFailureResult.analysis.rawResponse)
                    }
                }
                else {
                    DispatchQueue.main.async {
                        self.showAlert()
                    }
                }
                
            }
            else {
                if let raw = String(data: data, encoding: .utf8){
                    print("raw data: ",raw)
                }
                else{
                    print("no raw decodeable data")
                }
                
                DispatchQueue.main.async {
                    self.showAlert()
                }
            }
            
            
        }
        
        task.resume()
    }
    
    
    
    func showAlert(title : String = "Alert",mesage : String = "no coin related information found!"){
        let alert = UIAlertController(title: title, message: mesage, preferredStyle: .alert)
    
        alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: {_ in
            self.dismiss(animated: true)
        }))
    
        self.present(alert,animated: true)
    
    }

}

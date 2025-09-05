//
//  IdentifyCoinViewController.swift
//  CoinScannerDemo
//
//  Created by haroon on 21/08/2025.
//

import UIKit
import SVProgressHUD

class IdentifyCoinViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIDocumentPickerDelegate {
    
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var backBtn: UIButton!
    
    @IBOutlet weak var mergedImageView: UIImageView!
    var mergedImage : UIImage?
    
    @IBOutlet weak var coinNameView: UIView!
    @IBOutlet weak var coinNameLabel: UILabel!
    
    
    @IBOutlet weak var infoView: UIView!
    @IBOutlet weak var infoCollectionView: UICollectionView!
    var infoData : [RowModel] = []
    
    
    @IBOutlet weak var coinInfoView: UIView!

    @IBOutlet weak var obverseView: UIView!
    @IBOutlet weak var inscriptionView: UIView!
    @IBOutlet weak var inscriptionLabel: UILabel!
    
    @IBOutlet weak var mintingLabel: UILabel!
    
    @IBOutlet weak var reverseView: UIView!
    @IBOutlet weak var monogramView: UIView!
    @IBOutlet weak var monogramLabel: UILabel!
    @IBOutlet weak var calligraphyLabel: UILabel!
    
    
    @IBOutlet weak var historyView: UIView!
    @IBOutlet weak var historyTextView: UITextView!
    
    
    @IBOutlet weak var coinInfoBtnView: UIView!
    @IBOutlet weak var collectBtn: UIButton!
    @IBOutlet weak var docBtn: UIButton!
    @IBOutlet weak var shareBtn: UIButton!
    
    var coinData : AnalyzeCoinModel!
    var coinCollectionData : CoinCollection?
    var isComingFromCoinCollection : Bool = false
    
    

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        // top view
        
        self.topView.layer.cornerRadius = 25
        self.topView.layer.maskedCorners = [
            .layerMaxXMaxYCorner,
            .layerMinXMaxYCorner
        ]
        
        
        // main
        
        self.mergedImageView.image = self.mergedImage
        
        self.setDataToUI()
        
        
        // all rounded views
        
        self.createViewAccourdingToMyStyle(views: [
            self.coinNameView,
            self.infoView,
            self.coinInfoView,
            self.obverseView,
            self.inscriptionView,
            self.reverseView,
            self.monogramView,
            self.historyView
        ])
        
        
        // info collection view
        
        self.infoCollectionView.delegate = self
        self.infoCollectionView.dataSource = self
        
        
        // coin info btn view
        
        self.coinInfoBtnView.clipsToBounds = true
        self.coinInfoBtnView.layer.cornerRadius = 35
        self.coinInfoBtnView.layer.maskedCorners = [
            .layerMinXMinYCorner,
            .layerMaxXMinYCorner
        ]
        
        // collect btn
        if self.coinCollectionData != nil {
            self.changeCollectBtnUI()
        }
        
        self.collectBtn.layer.borderColor = #colorLiteral(red: 1, green: 0.7179999948, blue: 0.0120000001, alpha: 1)
        self.collectBtn.layer.borderWidth = 1
        self.collectBtn.layer.cornerRadius = 25
        self.collectBtn.layer.masksToBounds = true
        
        // doc btn
        self.createCircleBtnWithBorderColor(btn: self.docBtn)
        
        // share btn
        self.createCircleBtnWithBorderColor(btn: self.shareBtn)
        
    }

    
    // set data to ui
    
    func setDataToUI(){
        self.infoData = mapCoinDataToInfoRowModel(coinData: self.coinData)
        
        let analysis = coinData.analysis
        
        DispatchQueue.main.async {
            self.coinNameLabel.text = analysis.country
            
            self.infoCollectionView.reloadData()
            
            self.inscriptionLabel.text = analysis.obverse.inscription
            self.mintingLabel.text = analysis.obverse.yearOfMinting
            self.monogramLabel.text = analysis.reverse.monogram
            self.calligraphyLabel.text = analysis.reverse.calligraphy
            self.historyTextView.text = analysis.history
        }
    }
    
    
    
    
    
    // info collection view
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        infoData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "infocell", for: indexPath) as! InfoCollectionViewCell
        
        let data = self.infoData[indexPath.item]
        
        cell.keyLabel.text = data.key
        cell.keyLabel.textColor = .white
        
        
        cell.valueLabel.text = data.value
        cell.valueLabel.textColor = .button
        
        if indexPath.item % 2 == 0{
            cell.keyValueView.backgroundColor = .primary
            cell.keyValueView.layer.cornerRadius = 15
            cell.keyValueView.layer.masksToBounds = true
        }
        else{
            cell.keyValueView.backgroundColor = .secondary
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: 60)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return CGFloat(0)
    }
    
    
    func createViewAccourdingToMyStyle(views : [UIView]){
        
        for view in views {
            view.layer.cornerRadius = 15
            view.layer.masksToBounds = true
        }
        
    }
    
    
    func createCircleBtnWithBorderColor(btn : UIButton){
        btn.layer.borderColor = UIColor.button.cgColor
        btn.layer.borderWidth = 2
        btn.layer.cornerRadius = btn.frame.height / 2
        btn.layer.masksToBounds = true
    }
    
    
    // back btn
    
    
    @IBAction func backBtnAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    // collect btn
    
    @IBAction func collectBtnAction(_ sender: Any) {
        
        if let data = self.coinCollectionData{
            
            let alert = UIAlertController(title: "Alert", message: "This Will Remove Your Coin From Collection", preferredStyle: .alert)
            
            alert.addAction(UIAlertAction(title: "Remove", style: .destructive, handler: {_ in
                    
                Manager.shared.removeCoinCollection(coinCollection: data)
                
                DispatchQueue.main.async {
                    self.collectBtn.setTitle("Collect it", for: .normal)
                    self.collectBtn.backgroundColor = #colorLiteral(red: 0.1059999987, green: 0.2820000052, blue: 0.3729999959, alpha: 1)
                }
                
                self.coinCollectionData = nil
                
                if self.isComingFromCoinCollection{
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5){
                        self.dismiss(animated: true)
                    }
                }
                
            }))
            
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
            
            self.present(alert, animated: true)
            
            return
        }
        
        guard let image = mergedImage else {
            print("no merged image")
            return
        }
        
        SVProgressHUD.show()
        
        self.coinCollectionData = Manager.shared.addCoinCollection(image: image, coinData: coinData)
        
        self.changeCollectBtnUI()
    
        SVProgressHUD.dismiss()
    }
    
    
    
    func changeCollectBtnUI(){
        DispatchQueue.main.async {
            self.collectBtn.setTitle("Collected", for: .normal)
            self.collectBtn.backgroundColor = #colorLiteral(red: 1, green: 0.7179999948, blue: 0.0120000001, alpha: 1)
        }
    }
    
    
    // doc btn
    
    @IBAction func docBtnAction(_ sender: Any) {
        let data = self.getPdfDataAndFileName()
        
        self.saveFile(pdfData: data.pdfData, fileName: data.fileName)
    }
    
    
    func saveFile(pdfData : Data , fileName : String){
        let tempUrl = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        do{
            try pdfData.write(to: tempUrl)
            
            let picker = UIDocumentPickerViewController(forExporting: [tempUrl])
            
            picker.delegate = self
            
            self.present(picker,animated: true)
        }
        catch let error {
            print("error to save file : \(error.localizedDescription)")
        }
    }
    
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        print("file save at \(urls)")
        controller.dismiss(animated: true)
    }
    
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        controller.dismiss(animated: true)
    }
    
    
    
    // share btn
    
    
    @IBAction func shareBtnAction(_ sender: Any) {
        let data = self.getPdfDataAndFileName()
        
        self.shareFile(pdfData: data.pdfData, fileName: data.fileName)
    }
    
    
    func shareFile(pdfData : Data , fileName : String){
        let tempUrl = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        do{
            try pdfData.write(to: tempUrl)
            
            let activityVC = UIActivityViewController(activityItems: [tempUrl], applicationActivities: nil)
            
            if let popOver = activityVC.popoverPresentationController {
                popOver.sourceView = self.shareBtn
                popOver.sourceRect = self.shareBtn.bounds
            }
            
            self.present(activityVC, animated: true)
        }
        catch let error {
            print("error to share file : \(error.localizedDescription)")
        }
    }
    
    
    
    func getPdfDataAndFileName() -> (pdfData : Data ,fileName : String){
        let pdfData = IdentifyCoinPdfGenerator.createCoinPdf(image: self.mergedImage, coinData: self.coinData)
        
        let fileName = "Coin_\(self.coinData.analysis.country.trimmingCharacters(in: .whitespacesAndNewlines))_\(Date().timeIntervalSince1970).pdf"
        
        return (pdfData,fileName)
    }
    

}

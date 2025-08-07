//
//  CVsViewController.swift
//  CVMaker
//
//  Created by haroon on 31/07/2025.
//

import UIKit

class CVsViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, CvsTableViewCellDelegate, UIDocumentInteractionControllerDelegate {
    
    @IBOutlet weak var cvsTableView: UITableView!
    var cvs : [URL] = []
    
    @IBOutlet weak var noFileImageView: UIImageView!
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.loadAllCVs()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Your CVs"
        // Do any additional setup after loading the view.
        
        cvsTableView.delegate = self
        cvsTableView.dataSource = self
    }
    
    
    func loadAllCVs(){
        let fileManager = FileManager.default
        let docDir = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        
        let folderName = "CV Maker"
        
        let folderUrl = docDir.appendingPathComponent(folderName)
        
        do {
            let cvUrls = try fileManager.contentsOfDirectory(at: folderUrl, includingPropertiesForKeys: nil)
            
            self.cvs = cvUrls.filter {$0.pathExtension == "pdf"}
            
            DispatchQueue.main.async {
                self.cvsTableView.reloadData()
                
                self.checkIfNoFile()
            }
        }
        catch let error {
            print(error.localizedDescription)
        }
    }
    
    func checkIfNoFile(){
        if self.cvs.count == 0 {
            self.cvsTableView.backgroundView = self.noFileImageView
            self.cvsTableView.separatorStyle = .none
        }
        else {
            self.cvsTableView.backgroundView = nil
            self.cvsTableView.separatorStyle = .singleLine
        }
    }
    
    
    // table view
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cvs.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cvscell", for: indexPath) as! CvsTableViewCell
        
        let cv = cvs[indexPath.row]
        
        cell.delegate = self
        
        cell.filename.text = cv.lastPathComponent
        cell.filename.numberOfLines = 2
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        CGFloat(100)
    }
    
    
    // open cv btn action
    func didTapOpenFileBtn(at cell : CvsTableViewCell){
        guard let indexPath = self.cvsTableView.indexPath(for: cell) else {return}
        
        let cvUrl = cvs[indexPath.row]
        
        let vc = UIDocumentInteractionController(url: cvUrl)
        vc.delegate = self
        
        vc.presentPreview(animated: true)
    }
    
    func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        return self
    }
    
    // share cv btn action
    func didTapShareFileBtn(at cell : CvsTableViewCell){
        guard let indexPath = self.cvsTableView.indexPath(for: cell) else {return}
        
        let cvUrl = cvs[indexPath.row]
        
        let activityVC = UIActivityViewController(activityItems: [cvUrl], applicationActivities: nil)
        
        activityVC.popoverPresentationController?.sourceView = cell
        
        self.present(activityVC,animated: true)
    }
    
    // delete cv btn action
    func didTapDeleteFileBtn(at cell : CvsTableViewCell){
        guard let indexPath = self.cvsTableView.indexPath(for: cell) else {return}
        
        let fileUrl = cvs[indexPath.row]
        
        let alert = UIAlertController(title: "Delete", message: "Are you sure you want to delete this CV?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive, handler: {_ in
            
            do{
                try FileManager.default.removeItem(at: fileUrl)
                
                self.cvs.remove(at: indexPath.row)
                
                DispatchQueue.main.async{
                    self.checkIfNoFile()
                    self.cvsTableView.reloadData()
                }
                
                let alert = UIAlertController(title: "Success", message: "Your file has been deleted!", preferredStyle: .alert)
                
                alert.addAction(UIAlertAction(title: "OK", style: .default, handler: {_ in
                    DispatchQueue.main.async {
                        self.checkIfNoFile()
                    }
                    
                }))
                
                self.present(alert,animated: true)
                self.cvsTableView.reloadData()
            }
            catch let error {
                print(error.localizedDescription)
                
                let alert = UIAlertController(title: "Failed", message: "Failed to delete file", preferredStyle: .alert)
                
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                
                self.present(alert,animated: true)
            }
            
        }))
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        
        present(alert,animated: true)
        
    }
    
    
}



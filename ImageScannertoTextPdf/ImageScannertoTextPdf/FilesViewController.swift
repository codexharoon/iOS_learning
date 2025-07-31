//
//  FilesViewController.swift
//  ImageScannertoTextPdf
//
//  Created by haroon on 24/07/2025.
//

import UIKit

class FilesViewController: UIViewController , UITableViewDelegate, UITableViewDataSource, FilesTableViewCellDelegate, UIDocumentInteractionControllerDelegate {
    
    @IBOutlet weak var filesTableView: UITableView!
    
    var files : [URL] = []
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        loadFiles()
        filesTableView.reloadData()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        title = "Files"
        
        
        filesTableView.delegate = self
        filesTableView.dataSource = self
        
        
        loadFiles()
    }
    
    // get all files
    
    func loadFiles(){
        let fileManager = FileManager.default
        guard let docDir = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        
        do{
            let fileUrls = try fileManager.contentsOfDirectory(at: docDir, includingPropertiesForKeys: nil,)
            
            self.files = fileUrls
            
            DispatchQueue.main.async {
                self.filesTableView.reloadData()
            }
            
        }
        catch let error {
            print(error.localizedDescription)
        }
    }
    
    // table view
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return files.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "filecell", for: indexPath) as! FilesTableViewCell
        
        let fileUrl = files[indexPath.row]
        
        cell.docImage.image = UIImage(systemName: "doc.fill")
        cell.docImage.tintColor = fileUrl.pathExtension == "txt" ? UIColor.systemCyan : UIColor.systemRed
        
        cell.docName.text = "\(fileUrl.lastPathComponent.prefix(10))...\(fileUrl.pathExtension)"
        
        cell.delegate = self
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    //open file
    
    func didTapOpen(at cell : FilesTableViewCell){
        guard let indexPath = self.filesTableView.indexPath(for: cell) else {return}
        
        let fileUrl = files[indexPath.row]
        
        let vc = UIDocumentInteractionController(url: fileUrl)
        vc.delegate = self
        
        vc.presentPreview(animated: true)
    }
    
    func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        return self
    }
    
    // share file
    
    func didTapShare(at cell : FilesTableViewCell){
        guard let indexPath = self.filesTableView.indexPath(for: cell) else {return}
        
        let fileUrl = files[indexPath.row]
        
        let activityVC = UIActivityViewController(activityItems: [fileUrl], applicationActivities: nil)
        
        activityVC.popoverPresentationController?.sourceView = cell
        
        present(activityVC,animated: true)
    }
    
    // delete file
    
    func didTapDelete(at cell : FilesTableViewCell){
        guard let indexPath = self.filesTableView.indexPath(for: cell) else {return}
        
        let fileUrl = files[indexPath.row]
        
        let alert = UIAlertController(title: "Delete", message: "Are you sure you want to delete this file?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive, handler: {_ in
            
            do{
                try FileManager.default.removeItem(at: fileUrl)
                
                self.files.remove(at: indexPath.row)
                
                DispatchQueue.main.async{
                    self.filesTableView.reloadData()
                }
                
                let alert = UIAlertController(title: "Success", message: "Your file has been deleted!", preferredStyle: .alert)
                
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                
                self.present(alert,animated: true)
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

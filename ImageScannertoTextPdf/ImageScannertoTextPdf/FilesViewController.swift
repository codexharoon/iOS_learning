//
//  FilesViewController.swift
//  ImageScannertoTextPdf
//
//  Created by haroon on 24/07/2025.
//

import UIKit

class FilesViewController: UIViewController , UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var filesTableView: UITableView!
    
    var files : [URL] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        title = "Files"
        
        
        filesTableView.delegate = self
        filesTableView.dataSource = self
        
        
        loadFiles()
    }
    
    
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
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return files.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "filecell", for: indexPath) as! FilesTableViewCell
        
        let fileUrl = files[indexPath.row]
        
        cell.docImage.image = UIImage(systemName: "doc.fill")
        cell.docImage.tintColor = fileUrl.pathExtension == "txt" ? UIColor.blue : UIColor.red
        
        cell.docName.text = "\(fileUrl.lastPathComponent.prefix(10))...\(fileUrl.pathExtension)"
        
        
        return cell
    }

}

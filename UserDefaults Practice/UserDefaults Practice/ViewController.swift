//
//  ViewController.swift
//  UserDefaults Practice
//
//  Created by haroon on 23/07/2025.
//

import UIKit
import Toast

struct userDeafultsKeys {
    static let textInput = "textInput"
}

class ViewController: UIViewController {
    
    @IBOutlet weak var textInput: UITextField!
    
    let defaults = UserDefaults.standard
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        textInput.text = getData()
    }


    @IBAction func saveBtn(_ sender: UIButton) {
        saveData()
        
        self.view.makeToast("Your input has been saved!",duration : 1.5, position : .top)
        
//        self.view.makeToast("Your input has been saved!",position : .top, title : "Saved", image: UIImage(systemName: "checkmark.arrow.trianglehead.counterclockwise"))
    }
    
    
    func saveData(){
        guard let input = textInput.text else {return}
        
        defaults.set(input, forKey: userDeafultsKeys.textInput)
    }
    
    
    func getData() -> String{
        return defaults.string(forKey: userDeafultsKeys.textInput) ?? ""
    }
}


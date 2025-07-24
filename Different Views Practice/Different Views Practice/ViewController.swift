//
//  ViewController.swift
//  Different Views Practice
//
//  Created by haroon on 23/07/2025.
//

import UIKit

class ViewController: UIViewController {

    
    @IBOutlet weak var textInput: UITextField!
    
    
    @IBOutlet weak var datepicker: UIDatePicker!
    
    let dateFormatter = DateFormatter()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        dateFormatter.dateFormat = "DD/MM/YYYY"
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none
        
        textInput.inputView = datepicker
        textInput.text = dateFormatter.string(from: datepicker.date)
        
        datepicker.addTarget(self, action: #selector(DatePickerAction), for: .valueChanged)
    }


    @objc
    @IBAction func DatePickerAction(_ sender: Any) {
        print("from date picker action")
        
        print(dateFormatter.string(from: datepicker.date))
        
        DispatchQueue.main.async {
            self.textInput.text = self.dateFormatter.string(from: self.datepicker.date)
        }
        
        view.endEditing(true)
    }
}


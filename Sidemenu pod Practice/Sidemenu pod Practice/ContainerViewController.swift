//
//  ContainerViewController.swift
//  Sidemenu pod Practice
//
//  Created by haroon on 22/07/2025.
//

import UIKit
import SideMenu

class ContainerViewController: UIViewController {
    var sideMenu : SideMenuNavigationController?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        let menu = self.storyboard?.instantiateViewController(withIdentifier: "SideMenuNavigationController") as! SideMenuNavigationController
        
        sideMenu = menu
        sideMenu?.leftSide = true
        SideMenuManager.default.leftMenuNavigationController = menu
    }
    


    @IBAction func sideMenuBtn(_ sender: Any) {
        present(sideMenu!,animated: true)
    }
    
}

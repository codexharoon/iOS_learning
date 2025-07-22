//
//  ViewController.swift
//  Sidemenu pod Practice
//
//  Created by haroon on 22/07/2025.
//

import UIKit
import SideMenu

class ViewController: UIViewController {
    
    var sideMenu : SideMenuNavigationController?

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        let menu = self.storyboard?.instantiateViewController(withIdentifier: "SideMenuNavigationController") as! SideMenuNavigationController
        
        sideMenu = menu
        sideMenu?.leftSide = true
        SideMenuManager.default.leftMenuNavigationController = menu
        
        SideMenuManager.default.addPanGestureToPresent(toView: self.view)
        SideMenuManager.default.addScreenEdgePanGesturesToPresent(toView: self.view,forMenu: .left)

    }
    
    
    @IBAction func sideMenuBtn(_ sender: Any) {
        present(sideMenu!,animated: true)
    }
    

}


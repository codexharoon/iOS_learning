//
//  ViewController.swift
//  Sidemenu pod Practice
//
//  Created by haroon on 22/07/2025.
//

import UIKit
import SideMenu

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        SideMenuManager.default.addPanGestureToPresent(toView: self.view)
        SideMenuManager.default.addScreenEdgePanGesturesToPresent(toView: self.view,forMenu: .left)

    }
    

}


//
//  PreviewCvViewController.swift
//  CVMaker
//
//  Created by haroon on 04/08/2025.
//

import UIKit

class PreviewCvViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        if let CVTemplateView = Bundle.main.loadNibNamed("CVTemplateView", owner: nil, options: nil)?.first as? CVTemplateView {
            
            CVTemplateView.frame = view.frame
            CVTemplateView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            
            CVTemplateView.loadPersonalInfo()
            
            CVTemplateView.setupEducationCollectionView()
            CVTemplateView.loadEducationalInfo()
            
            CVTemplateView.setupExperienceCollectionView()
            CVTemplateView.loadExperienceInfo()
            
            view.addSubview(CVTemplateView)
        }
        
    }

}

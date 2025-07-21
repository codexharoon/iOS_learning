//
//  RobotoFontExtension.swift
//  CustomFonts Practice
//
//  Created by haroon on 21/07/2025.
//

import Foundation
import UIKit

extension UIFont {
    static func RobotoBold(size : CGFloat) -> UIFont? {
        return UIFont(name: "Roboto-Bold", size: size)
    }
    
    static func RobotoBlack(size: CGFloat) -> UIFont? {
        return UIFont(name: "Roboto-Black", size: size)
    }
    
    static func RobotoLight(size: CGFloat) -> UIFont? {
        return UIFont(name: "Roboto-Light", size: size)
    }
}

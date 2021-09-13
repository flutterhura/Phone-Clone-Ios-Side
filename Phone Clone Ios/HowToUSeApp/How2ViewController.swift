//
//  How2ViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 11/09/2021.
//

import UIKit

class How2ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

       
    }
    
    @IBAction func How2ToHow1(_ sender: Any) {
        performSegue(withIdentifier: "How2ToHow1", sender: self)
    }
    @IBAction func NextHow2(_ sender: UIButton) {
        performSegue(withIdentifier: "How2ToHow3", sender: self)
    }
    func ScreenSizesAll() {
        // iphone 5s,SE screen width 320
        if (self.view.frame.width == 320) {
        }    // iphone 6,6s,7,etc width 375 390 iphone 12
        else if (self.view.frame.width == 375 || self.view.frame.width == 390)
        {
        }   // iphone 7 plus, 8 plus, xs max,etc width 414
        else if (self.view.frame.width == 414 || self.view.frame.width == 428 || self.view.frame.width == 476) {
            
        }     // ipad pro 12.9
        else if (self.view.frame.width == 1024) {
           
        }    // ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                    self.view.frame.width == 810) {
        
        }   // ipad pro 9.7 , ipad air 2, ipad mini 4
        else if (self.view.frame.width == 768) {
            
        }
    }

    func hexStringToUIColor (hex:String) -> UIColor {
        var cString:String = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        if (cString.hasPrefix("#")) {
            cString.remove(at: cString.startIndex)
        }
        
        if ((cString.count) != 6) {
            return UIColor.gray
        }
        
        var rgbValue:UInt64 = 0
        Scanner(string: cString).scanHexInt64(&rgbValue)
        
        return UIColor(
            red: CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgbValue & 0x0000FF) / 255.0,
            alpha: CGFloat(1.0)
        )
    }}

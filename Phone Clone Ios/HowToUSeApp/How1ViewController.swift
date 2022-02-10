//
//  How1ViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 11/09/2021.
//

import UIKit

class How1ViewController: UIViewController {

   
    @IBOutlet weak var nextButtonHow1: UIButton!
    @IBOutlet weak var newPhone: UILabel!
    @IBOutlet weak var newPhoneContent: UILabel!
    @IBOutlet weak var oldPhone: UILabel!
    @IBOutlet weak var oldTextContext: UILabel!
    @IBOutlet weak var toolbarText: UILabel!
    @IBOutlet weak var NewPhoneView: UIView!
    @IBOutlet weak var OldView: UIView!
    
    @IBOutlet weak var testing: SemiCircleProgress!
    override func viewDidLoad() {
        super.viewDidLoad()
        // worki9ng on the progress bar
                ScreenSizesAll()
        AdsClassForAll.shared.loadInterstitial()
        AdsClassForAll.shared.intersitalCallBacks = self// Do any additional setup after loading the view.
    }
    
  
    
    @IBAction func backButtonHow1(_ sender: UIButton) {
        performSegue(withIdentifier: "how1ToView", sender: self)
        
    }
    @IBAction func NextButton(_ sender: Any) {
        print("Ad wasn't ready")
        self.performSegue(withIdentifier: "how1ToHow2", sender: self)
       
    }
   
    func ScreenSizesAll() {
        // iphone 5s,SE screen width 320
        if (self.view.frame.width == 320) {
                textSize(toolbar: 15, OldNewContent: 9, OldNew: 11, viewRadius: 10, viewRadiusWidth: 2)
        }
        // iphone 6,6s,7,etc width 375 390 iphone 12
        else if (self.view.frame.width == 375 || self.view.frame.width == 390)
        {
            textSize(toolbar: 17, OldNewContent: 11, OldNew: 13, viewRadius: 12, viewRadiusWidth: 4)
        }   // iphone 7 plus, 8 plus, xs max,etc width 414
        else if (self.view.frame.width == 414 || self.view.frame.width == 428 || self.view.frame.width == 476) {
            textSize(toolbar: 19, OldNewContent: 13, OldNew: 15, viewRadius: 12, viewRadiusWidth: 4)
        }
          // ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                    self.view.frame.width == 810) {
            textSize(toolbar: 26, OldNewContent: 20, OldNew: 22, viewRadius: 15, viewRadiusWidth: 6)
        }   // ipad pro 9.7 , ipad air 2, ipad mini 4
        else if (self.view.frame.width == 768) {
            textSize(toolbar: 22, OldNewContent: 18, OldNew: 18, viewRadius: 12, viewRadiusWidth: 4)
        } // ipad pro 12.9
        if (self.view.frame.width == 1024) {
            textSize(toolbar: 28, OldNewContent: 24, OldNew: 24, viewRadius: 15, viewRadiusWidth: 6)
        } 
    }
    func textSize(toolbar:Float,OldNewContent:Float,OldNew:Float,viewRadius:Float,viewRadiusWidth:Float) {
        
        OldView.layer.cornerRadius = CGFloat(viewRadius)
        OldView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        OldView.layer.borderWidth = CGFloat(viewRadiusWidth)
        NewPhoneView.layer.cornerRadius = CGFloat(viewRadius)
        NewPhoneView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        NewPhoneView.layer.borderWidth = CGFloat(viewRadiusWidth)
        
        toolbarText.font = UIFont(name: toolbarText.font.fontName, size: CGFloat(toolbar))
        newPhone.font = UIFont(name: newPhone.font.fontName, size: CGFloat(OldNew))
        newPhoneContent.font = UIFont(name: newPhoneContent.font.fontName, size: CGFloat(OldNewContent))
        
        oldPhone.font = UIFont(name: oldPhone.font.fontName, size: CGFloat(OldNew))
        oldTextContext.font = UIFont(name: oldTextContext.font.fontName, size: CGFloat(OldNewContent))
         nextButtonHow1.titleLabel?.font =  UIFont(name: "Helvetica", size: CGFloat(toolbar))
        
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
    }
}
extension How1ViewController : intersitialAdCallBacks{
    func addLoadedOnFullScreen() {
        
    }
    
    func addIsClosed() {
        performSegue(withIdentifier: "how1ToHow2", sender: self)
    }
    
    func addFailedToLoad() {
        performSegue(withIdentifier: "how1ToHow2", sender: self)
    }
    
    
}

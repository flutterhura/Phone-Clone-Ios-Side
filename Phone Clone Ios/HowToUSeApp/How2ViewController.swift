//
//  How2ViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 11/09/2021.
//

import UIKit

class How2ViewController: UIViewController {
    
    @IBOutlet weak var toolbarText: UILabel!
    @IBOutlet weak var barCodeHeading: UILabel!
    @IBOutlet weak var barCodeParagrafe: UILabel!
    @IBOutlet weak var imageTextContext: UILabel!
    @IBOutlet weak var imageTitle: UILabel!
    @IBOutlet weak var image25MB: UILabel!
    @IBOutlet weak var video65MB: UILabel!
    @IBOutlet weak var videoTitle: UILabel!
    
    @IBOutlet weak var imageCardView: UIView!
    @IBOutlet weak var videoCardView: UIView!
    
    @IBOutlet weak var nextButtonText: UIButton!
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        ScreenSizesAll()
        AdsClassForAll.shared.loadInterstitial()
        AdsClassForAll.shared.intersitalCallBacks = self
        
    }
    
    @IBAction func How2ToHow1(_ sender: Any) {
        performSegue(withIdentifier: "How2ToHow1", sender: self)
    }
    @IBAction func NextHow2(_ sender: UIButton) {
        print("Ad wasn't ready")
        self.performSegue(withIdentifier: "How2ToHow3", sender: self)
        
        
    }
    func ScreenSizesAll() {
        // iphone 5s,SE screen width 320
        if (self.view.frame.width == 320) {
            textSizeAccordingScreen(toolbarValue: 12, barHSValue: 9, imageVideoValue: 10, imageVideoSize: 8, cardRadius: 10, cardRadiusWidth: 2)
        }    // iphone 6,6s,7,etc width 375 390 iphone 12
        else if (self.view.frame.width == 375 || self.view.frame.width == 390)
        {
            textSizeAccordingScreen(toolbarValue: 16, barHSValue: 12, imageVideoValue: 14, imageVideoSize: 10, cardRadius: 10, cardRadiusWidth: 2)
        }   // iphone 7 plus, 8 plus, xs max,etc width 414
        else if (self.view.frame.width == 414 || self.view.frame.width == 428 || self.view.frame.width == 476) {
            textSizeAccordingScreen(toolbarValue: 18, barHSValue: 12, imageVideoValue: 14, imageVideoSize: 10, cardRadius: 10, cardRadiusWidth: 2)
            
        } // ipad pro 9.7 , ipad air 2, ipad mini 4
        else if (self.view.frame.width == 768) {
            textSizeAccordingScreen(toolbarValue: 20, barHSValue: 16, imageVideoValue: 18, imageVideoSize: 12, cardRadius: 10, cardRadiusWidth: 3)        }       // ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                 self.view.frame.width == 810) {
            textSizeAccordingScreen(toolbarValue: 20, barHSValue: 16, imageVideoValue: 18, imageVideoSize: 12, cardRadius: 10, cardRadiusWidth: 3)           }   // ipad pro 12.9
        else if (self.view.frame.width == 1024) {
            textSizeAccordingScreen(toolbarValue: 28, barHSValue: 20, imageVideoValue: 22, imageVideoSize: 16, cardRadius: 10, cardRadiusWidth: 4)
            
        }
    }
    func textSizeAccordingScreen(toolbarValue:Float,barHSValue:Float,imageVideoValue:Float,imageVideoSize:Float,cardRadius:Float,cardRadiusWidth:Float){
        toolbarText.font = UIFont(name: toolbarText.font.fontName, size: CGFloat(toolbarValue))
        
        barCodeHeading.font = UIFont(name: barCodeHeading.font.fontName, size: CGFloat(barHSValue))
        
        barCodeParagrafe.font = UIFont(name: barCodeParagrafe.font.fontName, size: CGFloat(barHSValue))
        
        imageTitle.font = UIFont(name: imageTitle.font.fontName, size: CGFloat(imageVideoValue))
        
        imageTextContext.font = UIFont(name: imageTextContext.font.fontName, size: CGFloat(barHSValue))
        
        image25MB.font = UIFont(name: image25MB.font.fontName, size: CGFloat(imageVideoSize))
        
        videoTitle.font = UIFont(name: videoTitle.font.fontName, size: CGFloat(imageVideoValue))
        
        video65MB.font = UIFont(name: video65MB.font.fontName, size: CGFloat(imageVideoSize))
        
        nextButtonText.titleLabel?.font =  UIFont(name: "Helvetica", size: CGFloat(toolbarValue))
        
        imageCardView.layer.cornerRadius = CGFloat(cardRadius)
        imageCardView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        imageCardView.layer.borderWidth = CGFloat(cardRadiusWidth)
        
        videoCardView.layer.cornerRadius = CGFloat(cardRadius)
        videoCardView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        videoCardView.layer.borderWidth = CGFloat(cardRadiusWidth)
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
extension How2ViewController : intersitialAdCallBacks{
    func addLoadedOnFullScreen() {
        
    }
    
    func addIsClosed() {
        performSegue(withIdentifier: "How2ToHow3", sender: self)
    }
    
    func addFailedToLoad() {
        performSegue(withIdentifier: "How2ToHow3", sender: self)
    }
    
    
}

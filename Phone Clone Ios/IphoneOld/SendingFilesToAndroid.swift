//
//  SendingFilesToAndroid.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 05/11/2021.
//

import UIKit

class SendingFilesToAndroid: UIViewController{
    
    @IBOutlet weak var totalDataUIView: UIView!
    @IBOutlet weak var documentUiView: UIView!
    
    @IBOutlet weak var audioUiView: UIView!
    @IBOutlet weak var videoUiView: UIView!
    @IBOutlet weak var imageUiView: UIView!
    
    @IBOutlet weak var toolbarHeading: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
        setFontSizeMultiScreen()
    }
    func setFontSizeMultiScreen() {
        // iphone 5s,SE screen width 320
        if (self.view.frame.width == 320) {
            makeCurveOfViews(cornerRadius: 12,borderWidth: 4)
        
            
        }
        // iphone 6,6s,7,etc width 375 390 iphone 12
        else if (self.view.frame.width == 375 || self.view.frame.width == 390) {
            makeCurveOfViews(cornerRadius: 12,borderWidth: 4)
            toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 20)
            
           
        }
        // iphone 7 plus, 8 plus, xs max,etc width 414
        else if (self.view.frame.width == 414 || self.view.frame.width == 428 || self.view.frame.width == 476) {
            makeCurveOfViews(cornerRadius: 12,borderWidth: 4)
            toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 22)
           
        }
        // ipad pro 12.9
        else if (self.view.frame.width == 1024) {
            makeCurveOfViews(cornerRadius: 28,borderWidth: 10)
          
        }
        // ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                    self.view.frame.width == 810) {
            makeCurveOfViews(cornerRadius: 28,borderWidth: 10)
           
        }
        // ipad pro 9.7 , ipad air 2, ipad mini 4
        else if (self.view.frame.width == 768) {
            makeCurveOfViews(cornerRadius: 14,borderWidth: 8)
          
        }
    }
    func makeCurveOfViews(cornerRadius:Float,borderWidth:Float){
       
        imageUiView.layer.cornerRadius = CGFloat(cornerRadius)
        imageUiView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        imageUiView.layer.borderWidth = CGFloat(borderWidth)
        
        videoUiView.layer.cornerRadius = CGFloat(cornerRadius)
        videoUiView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        videoUiView.layer.borderWidth = CGFloat(borderWidth)
        
        documentUiView.layer.cornerRadius = CGFloat(cornerRadius)
        documentUiView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        documentUiView.layer.borderWidth = CGFloat(borderWidth)
        
        audioUiView.layer.cornerRadius = CGFloat(cornerRadius)
        audioUiView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        audioUiView.layer.borderWidth = CGFloat(borderWidth)
        
        totalDataUIView.layer.cornerRadius = CGFloat(cornerRadius)
        totalDataUIView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        totalDataUIView.layer.borderWidth = CGFloat(borderWidth)
        
    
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

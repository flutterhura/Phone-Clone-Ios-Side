//
//  GetAllFilesController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 03/09/2021.
//

import UIKit

class GetAllFilesController: UIViewController {

    @IBOutlet weak var buttonSent: UIButton!
    @IBOutlet weak var imageView: UIView!
    @IBOutlet weak var videosView: UIView!
    @IBOutlet weak var documentViews: UIView!
    @IBOutlet weak var audioView: UIView!
    @IBOutlet weak var contectsView: UIView!
    
    @IBOutlet weak var toolbarSubTitle: UILabel!
    @IBOutlet weak var toolbarHeading: UILabel!
    @IBOutlet weak var fourSelectedText: UILabel!
    @IBOutlet weak var imageText: UILabel!
    @IBOutlet weak var videoText: UILabel!
    @IBOutlet weak var documnetText: UILabel!
    @IBOutlet weak var audioText: UILabel!
    @IBOutlet weak var contactText: UILabel!
    
    @IBOutlet weak var imageSizeText: UILabel!
    @IBOutlet weak var videoSizeText: UILabel!
    @IBOutlet weak var documentSizeText: UILabel!
    @IBOutlet weak var audioSizeText: UILabel!
    @IBOutlet weak var contactSizeText: UILabel!
    
  
    
    override func viewDidLoad() {
        super.viewDidLoad()
       
        setFontSizeMultiScreen()
        // Do any additional setup after loading the view.
    }
    
    func makeCurveOfViews(buttonCurve:Float ,cornerRadius:Float,borderWidth:Float){
        buttonSent.layer.cornerRadius = CGFloat(buttonCurve)
        imageView.layer.cornerRadius = CGFloat(cornerRadius)
        imageView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        imageView.layer.borderWidth = CGFloat(borderWidth)
        
        videosView.layer.cornerRadius = CGFloat(cornerRadius)
        videosView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        videosView.layer.borderWidth = CGFloat(borderWidth)
        
        documentViews.layer.cornerRadius = CGFloat(cornerRadius)
        documentViews.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        documentViews.layer.borderWidth = CGFloat(borderWidth)
        
        audioView.layer.cornerRadius = CGFloat(cornerRadius)
        audioView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        audioView.layer.borderWidth = CGFloat(borderWidth)
        
        contectsView.layer.cornerRadius = CGFloat(cornerRadius)
        contectsView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        contectsView.layer.borderWidth = CGFloat(borderWidth)
        
    }
    
    
    func setFontSizeMultiScreen() {
        // iphone 5s,SE screen width 320
        if (self.view.frame.width == 320) {
            makeCurveOfViews(buttonCurve: 10,cornerRadius: 12,borderWidth: 4)
            toolbarSubTitle.font = UIFont(name: toolbarSubTitle.font.fontName, size: 12)
           toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 20)
            fourSelectedText.font = UIFont(name: fourSelectedText.font.fontName, size: 18)
            
            imageText.font = UIFont(name: imageText.font.fontName, size: 16)
            videoText.font = UIFont(name: videoText.font.fontName, size: 16)
            documnetText.font = UIFont(name: documnetText.font.fontName, size: 16)
            audioText.font = UIFont(name: audioText.font.fontName, size: 16)
            contactText.font = UIFont(name: contactText.font.fontName, size: 16)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 12)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 12)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 12)
            audioSizeText.font = UIFont(name: audioSizeText.font.fontName, size: 12)
            contactSizeText.font = UIFont(name: contactSizeText.font.fontName, size: 12)
            
            
            buttonSent.titleLabel?.font = buttonSent.titleLabel?.font.withSize(14)
            
        }
        // iphone 6,6s,7,etc width 375 390 iphone 12
        else if (self.view.frame.width == 375 || self.view.frame.width == 390) {
            makeCurveOfViews(buttonCurve: 10,cornerRadius: 12,borderWidth: 4)
           toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 20)
            
            toolbarSubTitle.font = UIFont(name: toolbarSubTitle.font.fontName, size: 12)
            
            fourSelectedText.font = UIFont(name: fourSelectedText.font.fontName, size: 18)
            
            imageText.font = UIFont(name: imageText.font.fontName, size: 16)
            videoText.font = UIFont(name: videoText.font.fontName, size: 16)
            documnetText.font = UIFont(name: documnetText.font.fontName, size: 16)
            audioText.font = UIFont(name: audioText.font.fontName, size: 16)
            contactText.font = UIFont(name: contactText.font.fontName, size: 16)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 12)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 12)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 12)
            audioSizeText.font = UIFont(name: audioSizeText.font.fontName, size: 12)
            contactSizeText.font = UIFont(name: contactSizeText.font.fontName, size: 12)
            
            buttonSent.titleLabel?.font = buttonSent.titleLabel?.font.withSize(14)
        }
        // iphone 7 plus, 8 plus, xs max,etc width 414
        else if (self.view.frame.width == 414 || self.view.frame.width == 428 || self.view.frame.width == 476) {
            makeCurveOfViews(buttonCurve: 10,cornerRadius: 12,borderWidth: 4)
           toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 22)
            toolbarSubTitle.font = UIFont(name: toolbarSubTitle.font.fontName, size: 14)
            
            fourSelectedText.font = UIFont(name: fourSelectedText.font.fontName, size: 20)
            
            imageText.font = UIFont(name: imageText.font.fontName, size: 18)
            videoText.font = UIFont(name: videoText.font.fontName, size: 18)
            documnetText.font = UIFont(name: documnetText.font.fontName, size: 18)
            audioText.font = UIFont(name: audioText.font.fontName, size: 18)
            contactText.font = UIFont(name: contactText.font.fontName, size: 18)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 14)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 14)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 14)
            audioSizeText.font = UIFont(name: audioSizeText.font.fontName, size: 14)
            contactSizeText.font = UIFont(name: contactSizeText.font.fontName, size: 14)
            
            buttonSent.titleLabel?.font = buttonSent.titleLabel?.font.withSize(16)
            
        }
        // ipad pro 12.9
        else if (self.view.frame.width == 1024) {
            makeCurveOfViews(buttonCurve: 20,cornerRadius: 28,borderWidth: 10)
           toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 30)
            toolbarSubTitle.font = UIFont(name: toolbarSubTitle.font.fontName, size: 22)
            fourSelectedText.font = UIFont(name: fourSelectedText.font.fontName, size: 28)
            
            imageText.font = UIFont(name: imageText.font.fontName, size: 24)
            videoText.font = UIFont(name: videoText.font.fontName, size: 24)
            documnetText.font = UIFont(name: documnetText.font.fontName, size: 24)
            audioText.font = UIFont(name: audioText.font.fontName, size: 24)
            contactText.font = UIFont(name: contactText.font.fontName, size: 24)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 20)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 20)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 20)
            audioSizeText.font = UIFont(name: audioSizeText.font.fontName, size: 20)
            contactSizeText.font = UIFont(name: contactSizeText.font.fontName, size: 20)
            buttonSent.titleLabel?.font = buttonSent.titleLabel?.font.withSize(22)
        }
        // ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                    self.view.frame.width == 810) {
            makeCurveOfViews(buttonCurve: 20,cornerRadius: 28,borderWidth: 10)
           toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 28)
            
            toolbarSubTitle.font = UIFont(name: toolbarSubTitle.font.fontName, size: 20)
            
            fourSelectedText.font = UIFont(name: fourSelectedText.font.fontName, size: 26)
            
            imageText.font = UIFont(name: imageText.font.fontName, size: 22)
            videoText.font = UIFont(name: videoText.font.fontName, size: 22)
            documnetText.font = UIFont(name: documnetText.font.fontName, size: 22)
            audioText.font = UIFont(name: audioText.font.fontName, size: 22)
            contactText.font = UIFont(name: contactText.font.fontName, size: 22)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 18)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 18)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 18)
            audioSizeText.font = UIFont(name: audioSizeText.font.fontName, size: 18)
            contactSizeText.font = UIFont(name: contactSizeText.font.fontName, size: 18)
            buttonSent.titleLabel?.font = buttonSent.titleLabel?.font.withSize(20)
        }
        // ipad pro 9.7 , ipad air 2, ipad mini 4
        else if (self.view.frame.width == 768) {
            makeCurveOfViews(buttonCurve: 18,cornerRadius: 14,borderWidth: 8)
           toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 28)
            toolbarSubTitle.font = UIFont(name: toolbarSubTitle.font.fontName, size: 20)
            
            fourSelectedText.font = UIFont(name: fourSelectedText.font.fontName, size: 26)
            
            imageText.font = UIFont(name: imageText.font.fontName, size: 22)
            videoText.font = UIFont(name: videoText.font.fontName, size: 22)
            documnetText.font = UIFont(name: documnetText.font.fontName, size: 22)
            audioText.font = UIFont(name: audioText.font.fontName, size: 22)
            contactText.font = UIFont(name: contactText.font.fontName, size: 22)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 18)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 18)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 18)
            audioSizeText.font = UIFont(name: audioSizeText.font.fontName, size: 18)
            contactSizeText.font = UIFont(name: contactSizeText.font.fontName, size: 18)
            buttonSent.titleLabel?.font = buttonSent.titleLabel?.font.withSize(20)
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
    }


}

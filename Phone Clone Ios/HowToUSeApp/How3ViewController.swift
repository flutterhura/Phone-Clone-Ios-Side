//
//  How3ViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 11/09/2021.
//

import UIKit

class How3ViewController: UIViewController {
    let progressDialog:ProgressDialogView = ProgressDialogView()
    @IBOutlet weak var okayButtonText: UIButton!
    @IBOutlet weak var toolbarText: UILabel!
    @IBOutlet weak var sendText: UILabel!
    
    @IBOutlet weak var sendButtonText: UILabel!
    @IBOutlet weak var totalText: UILabel!
    @IBOutlet weak var totalDataText: UILabel!
    @IBOutlet weak var totalGBs: UILabel!
    @IBOutlet weak var totalPersentage: UILabel!
    @IBOutlet weak var imagesText: UILabel!
    @IBOutlet weak var imagePersentage: UILabel!
    @IBOutlet weak var images25Mb: UILabel!
    
    @IBOutlet weak var ImageView: UIView!
    @IBOutlet weak var totalView: UIView!
    @IBOutlet weak var sentButtonBackground: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        ScreenSizesAll()
        AdsClassForAll.shared.loadInterstitial()
        AdsClassForAll.shared.intersitalCallBacks = self
        // Do any additional setup after loading the view.
    }
    func showProgressDialog() {
        self.view.addSubview(progressDialog)
        self.progressDialog.show()
    }
    func hideProgressDialog() { self.progressDialog.hide() }
    @IBAction func how3Tohow2(_ sender: UIButton) {
        performSegue(withIdentifier: "how3ToHow2", sender: self)
    }
    
    @IBAction func OkayButton(_ sender: UIButton) {
        self.showProgressDialog()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { // Change `2.0` to the desired number of seconds.
           // Code you want to be delayed
            self.hideProgressDialog()
            if  AdsClassForAll.shared.interstitial != nil {
                AdsClassForAll.shared.interstitial!.present(fromRootViewController: self)
            } else {
                print("Ad wasn't ready")
                self.performSegue(withIdentifier: "how3ToViewModel", sender: self)
            }
        }
        
    }
    func ScreenSizesAll() {
        // iphone 5s,SE screen width 320
        if (self.view.frame.width == 320) {
            ChangingUIElements(sentBackgroundValue: 6, ImageTotalValue: 12, ImageTotalWidthValue: 3, toolbar: 16, sentTotalText: 10, sentButton: 12, TotalText: 12, ThirtyGB: 9, Persentage: 8, imagesTextValue: 12)
        }    // iphone 6,6s,7,etc width 375 390 iphone 12
        else if (self.view.frame.width == 375 || self.view.frame.width == 390)
        {
            ChangingUIElements(sentBackgroundValue: 6, ImageTotalValue: 12, ImageTotalWidthValue: 4, toolbar: 18, sentTotalText: 12, sentButton: 14, TotalText: 16, ThirtyGB: 11, Persentage: 10, imagesTextValue: 14)
        }   // iphone 7 plus, 8 plus, xs max,etc width 414
        else if (self.view.frame.width == 414 || self.view.frame.width == 428 || self.view.frame.width == 476) {
            ChangingUIElements(sentBackgroundValue: 6, ImageTotalValue: 12, ImageTotalWidthValue: 4, toolbar: 20, sentTotalText: 14, sentButton: 15, TotalText: 18, ThirtyGB: 11, Persentage: 10, imagesTextValue: 14)        }
        // ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                 self.view.frame.width == 810) {
            ChangingUIElements(sentBackgroundValue: 6, ImageTotalValue: 16, ImageTotalWidthValue: 6, toolbar: 24, sentTotalText: 22, sentButton: 20, TotalText: 28, ThirtyGB: 18, Persentage: 15, imagesTextValue: 23)
            
        }   // ipad pro 9.7 , ipad air 2, ipad mini 4
        else if (self.view.frame.width == 768) {
            ChangingUIElements(sentBackgroundValue: 6, ImageTotalValue: 16, ImageTotalWidthValue: 6, toolbar: 22, sentTotalText: 18, sentButton: 20, TotalText: 26, ThirtyGB: 16, Persentage: 16, imagesTextValue: 20)
            
        }
        // ipad pro 12.9
        else if (self.view.frame.width == 1024) {
            ChangingUIElements(sentBackgroundValue: 6, ImageTotalValue: 16, ImageTotalWidthValue: 6, toolbar: 30, sentTotalText: 24, sentButton: 22, TotalText: 30, ThirtyGB: 19, Persentage: 17, imagesTextValue: 25)
        }
    }
    func ChangingUIElements(sentBackgroundValue:Float,ImageTotalValue:Float,ImageTotalWidthValue:Float,toolbar:Float,sentTotalText:Float,sentButton:Float,TotalText:Float,ThirtyGB:Float,Persentage:Float,imagesTextValue:Float) {
        sentButtonBackground.layer.cornerRadius = CGFloat(sentBackgroundValue)
        
        ImageView.layer.cornerRadius = CGFloat(ImageTotalValue)
        ImageView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        ImageView.layer.borderWidth = CGFloat(ImageTotalWidthValue)
        
        totalView.layer.cornerRadius = CGFloat(ImageTotalValue)
        totalView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        totalView.layer.borderWidth = CGFloat(ImageTotalWidthValue)
        
        toolbarText.font = UIFont(name: toolbarText.font.fontName, size: CGFloat(toolbar))
        sendText.font = UIFont(name: sendText.font.fontName, size: CGFloat(sentTotalText))
        sendButtonText.font = UIFont(name: sendButtonText.font.fontName, size: CGFloat(sentButton))
        
        totalText.font = UIFont(name: totalText.font.fontName, size: CGFloat(sentTotalText))
        totalDataText.font = UIFont(name: totalDataText.font.fontName, size: CGFloat(TotalText))
        
        totalGBs.font = UIFont(name: totalGBs.font.fontName, size: CGFloat(ThirtyGB))
        totalPersentage.font = UIFont(name: totalPersentage.font.fontName, size: CGFloat(Persentage))
        imagesText.font = UIFont(name: imagesText.font.fontName, size: CGFloat(imagesTextValue))
        
        imagePersentage.font = UIFont(name: imagePersentage.font.fontName, size: CGFloat(Persentage))
        images25Mb.font = UIFont(name: images25Mb.font.fontName, size: CGFloat(Persentage))
        okayButtonText.titleLabel?.font =  UIFont(name: "Helvetica", size: CGFloat(toolbar))
        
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
extension How3ViewController : intersitialAdCallBacks{
    func addLoadedOnFullScreen() {
        
    }
    
    func addIsClosed() {
        performSegue(withIdentifier: "how3ToViewModel", sender: self)
    }
    
    func addFailedToLoad() {
        performSegue(withIdentifier:"how3ToViewModel", sender: self)
    }
    
    
}

//
//  ViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 03/09/2021.
//

import UIKit
import Lottie

class ViewController: UIViewController, SideNavigationViewControllerDelegate{
    func HideSideNavigation() {
        self.hideSideNavigationView()
    }
    
  
    
    
    @IBOutlet weak var NewPhoneView: UIView!
    @IBOutlet weak var OldPhoneView: UIView!
    @IBOutlet weak var SideNavigationCordinate: NSLayoutConstraint!
    @IBOutlet weak var HowToUseAppView: UIView!
    @IBOutlet weak var AboutThisAppView: UIView!

    @IBOutlet weak var PhoneAnimationLottie: AnimationView!
    
    @IBOutlet weak var SideNavigationBackground: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        LoadLottieAnimation()
        ChangeViewsAccordingScrees()
        SideNavigationBackground.isHidden=true
        
    }
    
    var sideViewController : SideNavigationViewController?
    func ChangeViewsAccordingScrees(){
    
        makeCurveAndShadowCenterViews(cornerRadius: 12, borderWidth: 2, shadowOpacity: 0.3, widthHeight: 2, shawdowRadius: 0.4)
        makeCurveAndShadowBottomViews(cornerRadius: 12, borderWidth: 3)
    }
    
    @IBAction func tagGestureClickLisner(_ sender: UITapGestureRecognizer) {
        self.hideSideNavigationView()
    }
    func hideSideNavigationView(){
        
        UIView.animate(withDuration: 0.1) {
            self.SideNavigationCordinate.constant = 10
            self.view.layoutIfNeeded()
        } completion: { (status) in
            self.SideNavigationBackground.alpha = 0.0
            UIView.animate(withDuration: 0.1) {
                self.SideNavigationCordinate.constant = -280
                self.view.layoutIfNeeded()
            } completion: { (status) in
                self.SideNavigationBackground.isHidden = true
                self.isHamburgerMenuShown = false
               
            }
        }
        
    }
    func openSideNavigation() {
        UIView.animate(withDuration: 0.1) {
            self.SideNavigationCordinate.constant = 10
            self.view.layoutIfNeeded()
        } completion: { (status) in
            self.SideNavigationBackground.alpha = 0.4
            self.SideNavigationBackground.isHidden = false
            UIView.animate(withDuration: 0.1) {
                self.SideNavigationCordinate.constant = 0
                self.view.layoutIfNeeded()
            } completion: { (status) in
                self.SideNavigationBackground.isHidden = false
                self.isHamburgerMenuShown = true
            }

        }
    }
    func makeCurveAndShadowCenterViews(cornerRadius:Float,borderWidth:Float,shadowOpacity:Float,widthHeight:Float,shawdowRadius:Float)
    {
        
        NewPhoneView.layer.cornerRadius = CGFloat(cornerRadius)
        NewPhoneView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        NewPhoneView.layer.borderWidth = CGFloat(borderWidth)
        
        NewPhoneView.layer.shadowOpacity = shadowOpacity
        NewPhoneView.layer.shadowOffset = CGSize(width: CGFloat(widthHeight), height:CGFloat(widthHeight))
        NewPhoneView.layer.shadowRadius = CGFloat(shawdowRadius)
        NewPhoneView.layer.shadowColor = UIColor.darkGray.cgColor
        
        OldPhoneView.layer.shadowOpacity = shadowOpacity
        OldPhoneView.layer.shadowOffset = CGSize(width: CGFloat(widthHeight), height:CGFloat(widthHeight))
        OldPhoneView.layer.shadowRadius = CGFloat(shawdowRadius)
        OldPhoneView.layer.shadowColor = UIColor.darkGray.cgColor
        
        OldPhoneView.layer.cornerRadius = CGFloat(cornerRadius)
        OldPhoneView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        OldPhoneView.layer.borderWidth = CGFloat(borderWidth)
        
    }
    func makeCurveAndShadowBottomViews(cornerRadius:Float,borderWidth:Float){
        HowToUseAppView.layer.cornerRadius = CGFloat(cornerRadius)
        HowToUseAppView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        HowToUseAppView.layer.borderWidth = CGFloat(borderWidth)

        AboutThisAppView.layer.cornerRadius = CGFloat(cornerRadius)
        AboutThisAppView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        AboutThisAppView.layer.borderWidth = CGFloat(borderWidth)

    }
    func LoadLottieAnimation() {
        PhoneAnimationLottie.loopMode = .loop
        PhoneAnimationLottie.play()
    }
    
    @IBAction func ButtonSideNavigation(_ sender: UIButton) {
     openSideNavigation()
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier == "sideNavigationSegva")
        {
            if let controller = segue.destination as? SideNavigationViewController
            {
                self.sideViewController = controller
                self.sideViewController?.delegate = self
            }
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

    private var isHamburgerMenuShown:Bool = false
    private var beginPoint:CGFloat = 0.0
    private var difference:CGFloat = 0.0
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        print("touchesBegan")
        print(isHamburgerMenuShown)
        if (isHamburgerMenuShown)
        {
             if let touch = touches.first
            {
                let location = touch.location(in: SideNavigationBackground)
                beginPoint = location.x
            }
        }else{
            if let touch = touches.first
           {
               let location = touch.location(in: SideNavigationBackground)
                
                if(location.x==beginPoint){
                    beginPoint = location.x
                }
                
           }
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        print(print("touchesMoved"))
        if (isHamburgerMenuShown)
        {
            if let touch = touches.first
            {
                let location = touch.location(in: SideNavigationBackground)
                
                let differenceFromBeginPoint = beginPoint - location.x
                
                if (differenceFromBeginPoint>0 || differenceFromBeginPoint<280)
                {
                    difference = differenceFromBeginPoint
                    self.SideNavigationCordinate.constant = -differenceFromBeginPoint
                    self.SideNavigationBackground.alpha = 0.4-(0.4*differenceFromBeginPoint/280)
                }
            }
        }else{
            if let touch = touches.first
            {
                let location = touch.location(in: SideNavigationBackground)
                
                let differenceFromBeginPoint = beginPoint + location.x
                
                if (differenceFromBeginPoint>0 || differenceFromBeginPoint<280)
                {
                    difference = differenceFromBeginPoint
                    self.SideNavigationCordinate.constant = +differenceFromBeginPoint
                    self.SideNavigationBackground.alpha = 0.4+(0.4*differenceFromBeginPoint/280)
                }
            }
        }
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        print("touchesEnd")
        if (isHamburgerMenuShown)
        {
            if (difference>140)
            {
                UIView.animate(withDuration: 0.1) {
                    self.SideNavigationCordinate.constant = -290
                } completion: { (status) in
                    self.SideNavigationBackground.alpha = 0.0
                    self.isHamburgerMenuShown = false
                    self.SideNavigationBackground.isHidden = true
                }
            }
            else{
                UIView.animate(withDuration: 0.1) {
                    self.SideNavigationCordinate.constant = -10
                } completion: { (status) in
                    self.SideNavigationBackground.alpha = 0.4
                    self.isHamburgerMenuShown = true
                    self.SideNavigationBackground.isHidden = false
                }
            }
        }else{
            if (difference>140)
            {
                UIView.animate(withDuration: 0.1) {
                    self.SideNavigationCordinate.constant = 280
                } completion: { (status) in
                    self.SideNavigationBackground.alpha = 0.4
                    self.isHamburgerMenuShown = true
                    self.SideNavigationBackground.isHidden = false
                }
            }
            else{
                UIView.animate(withDuration: 0.1) {
                    self.SideNavigationCordinate.constant = 10
                } completion: { (status) in
                    self.SideNavigationBackground.alpha = 0.4
                    self.isHamburgerMenuShown = true
                    self.SideNavigationBackground.isHidden = false
                }
            }        }
    }
}


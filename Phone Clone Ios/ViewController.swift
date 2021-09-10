//
//  ViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 03/09/2021.
//

import UIKit
import Lottie

class ViewController: UIViewController, SideNavigationViewControllerDelegate{

    @IBOutlet weak var NewPhoneView: UIView!
    @IBOutlet weak var OldPhoneView: UIView!
    @IBOutlet weak var SideNavigationCordinate: NSLayoutConstraint!
    @IBOutlet weak var HowToUseAppView: UIView!
    @IBOutlet weak var AboutThisAppView: UIView!
    @IBOutlet weak var PhoneAnimationLottie: AnimationView!
    @IBOutlet weak var SideNavigationBackground: UIView!
    // text changing
    @IBOutlet weak var toolbarHeading: UILabel!
    @IBOutlet weak var toolbarSubheading: UILabel!
    
    @IBOutlet weak var OldPhoneText: UILabel!
    @IBOutlet weak var NewPhoneText: UILabel!
    @IBOutlet weak var HowToUseAppText: UILabel!
    @IBOutlet weak var AboutTheAppText: UILabel!
    //stackview
    @IBOutlet weak var StackViewCenter: UIStackView!
    //cordinates
    @IBOutlet weak var oldViewLeadingCordinate: NSLayoutConstraint!
    @IBOutlet weak var oldPhoneTopCordinates: NSLayoutConstraint!
    @IBOutlet weak var newPhoneLeadingConstrain: NSLayoutConstraint!
    @IBOutlet weak var newPhoneTopContrains: NSLayoutConstraint!
    
    @IBOutlet weak var OldPhoneTextConstrainLeading: NSLayoutConstraint!
    @IBOutlet weak var NewPhoneTextLeadingConstrain: NSLayoutConstraint!
    override func viewDidLoad() {
        super.viewDidLoad()
        self.LoadLottieAnimation()
        self.ScreenSizesAll()
        self.SideNavigationBackground.isHidden=true
        
    }
    func HideSideNavigation() {
        self.hideSideNavigationView()
    }
    
    var sideViewController : SideNavigationViewController?
  
    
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
    
    
    func ScreenSizesAll() {
        // iphone 5s,SE screen width 320
        if (self.view.frame.width == 320) {
            makeCurveAndShadowCenterViews(cornerRadius: 12, borderWidth: 2, shadowOpacity: 0.3, widthHeight: 2, shawdowRadius: 0.4)
            makeCurveAndShadowBottomViews(cornerRadius: 12, borderWidth: 3)
            AllText(toolbarHeadingValue: 24, toolbarSubHeadingValue: 12, NewOldValue: 17, HowAboutValue: 16)
        }
        // iphone 6,6s,7,etc width 375 390 iphone 12
        else if (self.view.frame.width == 375 || self.view.frame.width == 390)
        {
            makeCurveAndShadowCenterViews(cornerRadius: 12, borderWidth: 2, shadowOpacity: 0.3, widthHeight: 2, shawdowRadius: 0.4)
            makeCurveAndShadowBottomViews(cornerRadius: 12, borderWidth: 3)
            AllText(toolbarHeadingValue: 24, toolbarSubHeadingValue: 12, NewOldValue: 17, HowAboutValue: 16)
        }
        // iphone 7 plus, 8 plus, xs max,etc width 414
        else if (self.view.frame.width == 414 || self.view.frame.width == 428 || self.view.frame.width == 476) {
            makeCurveAndShadowCenterViews(cornerRadius: 12, borderWidth: 2, shadowOpacity: 0.3, widthHeight: 2, shawdowRadius: 0.4)
            makeCurveAndShadowBottomViews(cornerRadius: 14, borderWidth: 5)
            AllText(toolbarHeadingValue: 26, toolbarSubHeadingValue: 14, NewOldValue: 19, HowAboutValue: 18)
        }
        
        // ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                    self.view.frame.width == 810) {
            
                makeCurveAndShadowCenterViews(cornerRadius: 12, borderWidth: 2, shadowOpacity: 0.3, widthHeight: 2, shawdowRadius: 0.4)
                makeCurveAndShadowBottomViews(cornerRadius: 16, borderWidth: 7)
                AllText(toolbarHeadingValue: 28, toolbarSubHeadingValue: 16, NewOldValue: 21, HowAboutValue: 20)
        }
        // ipad pro 9.7 , ipad air 2, ipad mini 4
        else if (self.view.frame.width == 768) {
            
                makeCurveAndShadowCenterViews(cornerRadius: 12, borderWidth: 2, shadowOpacity: 0.3, widthHeight: 2, shawdowRadius: 0.4)
                makeCurveAndShadowBottomViews(cornerRadius: 16, borderWidth: 7)
                AllText(toolbarHeadingValue: 28, toolbarSubHeadingValue: 16, NewOldValue: 21, HowAboutValue: 20)
        }
        // ipad pro 12.9
        else if (self.view.frame.width == 1024) {
            makeCurveAndShadowCenterViews(cornerRadius: 16, borderWidth: 7, shadowOpacity: 0.3, widthHeight: 2, shawdowRadius: 0.4)
            makeCurveAndShadowBottomViews(cornerRadius: 16, borderWidth: 7)
            AllText(toolbarHeadingValue: 32, toolbarSubHeadingValue: 20, NewOldValue: 24, HowAboutValue: 23)
            UiElimentsSettings(stackViewSetting: 80, OldViewLeading: 20, OldViewTop: 20, NewViewTop: 20, NewViewLeading: 20,textConstrain: 40)
        }
    }
    func UiElimentsSettings(stackViewSetting:Float,OldViewLeading:Float,OldViewTop:Float,NewViewTop:Float,NewViewLeading:Float,textConstrain:Float) {
        StackViewCenter.spacing=CGFloat(stackViewSetting)
        oldViewLeadingCordinate.constant=CGFloat(OldViewLeading)
        OldPhoneTextConstrainLeading.constant=CGFloat(textConstrain)
        oldPhoneTopCordinates.constant=CGFloat(OldViewTop)
        newPhoneTopContrains.constant=CGFloat(NewViewTop)
        newPhoneLeadingConstrain.constant=CGFloat(NewViewLeading)
        NewPhoneTextLeadingConstrain.constant=CGFloat(textConstrain)
    }
    func makeCurveAndShadowBottomViews(cornerRadius:Float,borderWidth:Float){
        HowToUseAppView.layer.cornerRadius = CGFloat(cornerRadius)
        HowToUseAppView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        HowToUseAppView.layer.borderWidth = CGFloat(borderWidth)
        
        AboutThisAppView.layer.cornerRadius = CGFloat(cornerRadius)
        AboutThisAppView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        AboutThisAppView.layer.borderWidth = CGFloat(borderWidth)
    }
    func AllText(toolbarHeadingValue:Float,toolbarSubHeadingValue:Float,NewOldValue:Float,HowAboutValue:Float) {
        //text Sizes
   
        toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: CGFloat(toolbarHeadingValue))
    
        toolbarSubheading.font = UIFont(name: toolbarSubheading.font.fontName, size: CGFloat(toolbarSubHeadingValue))
    
        OldPhoneText.font = UIFont(name: OldPhoneText.font.fontName, size: CGFloat(NewOldValue))
        NewPhoneText.font = UIFont(name: NewPhoneText.font.fontName, size: CGFloat(NewOldValue))
    
        HowToUseAppText.font = UIFont(name: HowToUseAppText.font.fontName, size: CGFloat(HowAboutValue))
        AboutTheAppText.font = UIFont(name: AboutTheAppText.font.fontName, size: CGFloat(HowAboutValue))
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
    private var isHamburgerMenuStart:Bool = false
    
    private var beginPoint:CGFloat = 0.0
    private var difference:CGFloat = 0.0
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = touches.first
        {
            if OldPhoneView == touch.view{
                print("here in view")
                performSegue(withIdentifier: "ViewControllerToQrCode", sender: self)
            }
        }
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
                print(location.x)
                if(location.x>0 && location.x<4){
                    
                    isHamburgerMenuStart=true
                    
                }
                
            }
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        
        if (isHamburgerMenuShown)
        {
            print(print("touchesMovedTrue"))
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
                if(location.x==0 || isHamburgerMenuStart){
                    isHamburgerMenuStart=true
                    let differenceFromBeginPoint = -270 + location.x
                    
                    if (location.x>0.0 && location.x < 270)
                    {
                        print(location.x)
                        difference = differenceFromBeginPoint
                        self.SideNavigationCordinate.constant = +differenceFromBeginPoint
                        self.SideNavigationBackground.alpha = 0.4
                        
                        
                    }
                }
                
            }
        }
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        print("touchesEnd")
        if (isHamburgerMenuShown)
        {
            print(print("touchesEndTrue"))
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
            if(isHamburgerMenuStart){
                print(print("touchesEndFalase0"))
                UIView.animate(withDuration: 0.1) {
                    self.SideNavigationCordinate.constant = 0
                } completion: { (status) in
                    self.SideNavigationBackground.alpha = 0.4
                    self.isHamburgerMenuShown = true
                    self.isHamburgerMenuStart=false
                    self.SideNavigationBackground.isHidden = false
                }
            }
            
            
        }
    }
}


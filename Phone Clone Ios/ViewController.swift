//
//  ViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 03/09/2021.
//

import UIKit
import Lottie
import Photos

class ViewController: UIViewController, SideNavigationViewControllerDelegate{

    @IBOutlet weak var AboutAppView: UIView!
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
    
    @IBOutlet weak var OldTextArrowRightConstrain: NSLayoutConstraint!
    @IBOutlet weak var OldPhoneTextConstrainLeading: NSLayoutConstraint!
    @IBOutlet weak var NewPhoneTextLeadingConstrain: NSLayoutConstraint!
    
    @IBOutlet weak var OldTextBotttomConstrain: NSLayoutConstraint!
    @IBOutlet weak var OldTextBottomConstrain: NSLayoutConstraint!
    
    @IBOutlet weak var NewTextBottomConstrain: NSLayoutConstraint!
    
    @IBOutlet weak var NewTextArrowBottomConstrain: NSLayoutConstraint!
    @IBOutlet weak var NewTextArrowRightConstrain: NSLayoutConstraint!
    
    @IBOutlet weak var OldTextArrowBottom: NSLayoutConstraint!
    
    var hereToQrCodeNewOrOld: Character?
    var countOfViewDidLoad = 0
    override func viewDidLoad() {
        super.viewDidLoad()
        self.LoadLottieAnimation()
        self.ScreenSizesAll()
        self.SideNavigationBackground.isHidden=true
    }
    func testingAndGettingAllVideos(){
        
        var size: Int64 = 0
        var count = 0
        let manager = PHImageManager.default()
            let option = PHVideoRequestOptions()
        PHPhotoLibrary.requestAuthorization { (status) -> Void in
                    let allVidOptions = PHFetchOptions()
    
            allVidOptions.predicate = NSPredicate(format: "mediaType = %d", PHAssetMediaType.video.rawValue)
                    allVidOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: true)]
            let allVids = PHAsset.fetchAssets(with: allVidOptions)
        
                  let resources = PHAssetResource.assetResources(for: allVids[0]) // your PHAssetNo
          
                       var sizeOnDiskTest: Int64? = 0

                       if let resource = resources.first {
                         let unsignedInt64 = resource.value(forKey: "fileSize") as? CLong
                         sizeOnDiskTest = Int64(bitPattern: UInt64(unsignedInt64!))
                          
                           print("file size test 0 \(sizeOnDiskTest)")
                       
                       }
            allVids.enumerateObjects { (single, index, bool) in
                
//     
                let resources = PHAssetResource.assetResources(for: single) // your PHAssetNo
        
                     var sizeOnDisk: Int64? = 0

                     if let resource = resources.first {
                       let unsignedInt64 = resource.value(forKey: "fileSize") as? CLong
                       sizeOnDisk = Int64(bitPattern: UInt64(unsignedInt64!))
                         size = size + sizeOnDisk!
                     
                     }
                
            }
            print("completed so total == \(size)")

                }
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
            AllText(toolbarHeadingValue: 23, toolbarSubHeadingValue: 11, NewOldValue: 15, HowAboutValue: 14)
            UiElimentsSettings(stackViewSetting: 10, OldViewLeading: 10, OldViewTop: 10, NewViewTop: 10, NewViewLeading: 10,textConstrain: 12,arrowConstrain: 12)
        }
        // iphone 6,6s,7,etc width 375 390 iphone 12
        else if (self.view.frame.width == 375 || self.view.frame.width == 390)
        {
            makeCurveAndShadowCenterViews(cornerRadius: 12, borderWidth: 2, shadowOpacity: 0.3, widthHeight: 2, shawdowRadius: 0.4)
            makeCurveAndShadowBottomViews(cornerRadius: 12, borderWidth: 3)
            AllText(toolbarHeadingValue: 23, toolbarSubHeadingValue: 11, NewOldValue: 15, HowAboutValue: 14)
            UiElimentsSettings(stackViewSetting: 10, OldViewLeading: 10, OldViewTop: 10, NewViewTop: 10, NewViewLeading: 10,textConstrain: 12,arrowConstrain: 12)
        }
        // iphone 7 plus, 8 plus, xs max,etc width 414
        else if (self.view.frame.width == 414 || self.view.frame.width == 428 || self.view.frame.width == 476) {
            makeCurveAndShadowCenterViews(cornerRadius: 12, borderWidth: 2, shadowOpacity: 0.3, widthHeight: 2, shawdowRadius: 0.4)
            makeCurveAndShadowBottomViews(cornerRadius: 12, borderWidth: 3)
            AllText(toolbarHeadingValue: 24, toolbarSubHeadingValue: 12, NewOldValue: 17, HowAboutValue: 16)
            UiElimentsSettings(stackViewSetting: 10, OldViewLeading: 10, OldViewTop: 10, NewViewTop: 10, NewViewLeading: 10,textConstrain: 12,arrowConstrain: 12)
        }
        
        // ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                    self.view.frame.width == 810) {
            
            makeCurveAndShadowCenterViews(cornerRadius: 18, borderWidth: 5, shadowOpacity: 0.3, widthHeight: 2, shawdowRadius: 0.4)
            makeCurveAndShadowBottomViews(cornerRadius: 18, borderWidth: 7)
            AllText(toolbarHeadingValue: 34, toolbarSubHeadingValue: 18, NewOldValue: 22, HowAboutValue: 21)
            UiElimentsSettings(stackViewSetting: 80, OldViewLeading: 10, OldViewTop: 20, NewViewTop: 20, NewViewLeading: 10,textConstrain: 20,arrowConstrain: 12)
        }
        // ipad pro 9.7 , ipad air 2, ipad mini 4
        else if (self.view.frame.width == 768) {
            
            makeCurveAndShadowCenterViews(cornerRadius: 18, borderWidth: 5, shadowOpacity: 0.3, widthHeight: 2, shawdowRadius: 0.4)
            makeCurveAndShadowBottomViews(cornerRadius: 18, borderWidth: 7)
            AllText(toolbarHeadingValue: 34, toolbarSubHeadingValue: 18, NewOldValue: 22, HowAboutValue: 21)
            UiElimentsSettings(stackViewSetting: 80, OldViewLeading: 10, OldViewTop: 20, NewViewTop: 20, NewViewLeading: 10,textConstrain: 20,arrowConstrain: 12)
        }
        // ipad pro 12.9
        else if (self.view.frame.width == 1024) {
            makeCurveAndShadowCenterViews(cornerRadius: 20, borderWidth: 7, shadowOpacity: 0.3, widthHeight: 2, shawdowRadius: 0.4)
            makeCurveAndShadowBottomViews(cornerRadius: 20, borderWidth: 9)
            AllText(toolbarHeadingValue: 40, toolbarSubHeadingValue: 24, NewOldValue: 28, HowAboutValue: 27)
            UiElimentsSettings(stackViewSetting: 80, OldViewLeading: 20, OldViewTop: 20, NewViewTop: 20, NewViewLeading: 20,textConstrain: 40,arrowConstrain: 12)
        }
    }
    func UiElimentsSettings(stackViewSetting:Float,OldViewLeading:Float,OldViewTop:Float,NewViewTop:Float,NewViewLeading:Float,textConstrain:Float,arrowConstrain:Float) {
        StackViewCenter.spacing=CGFloat(stackViewSetting)
        oldViewLeadingCordinate.constant=CGFloat(OldViewLeading)
  
        oldPhoneTopCordinates.constant=CGFloat(OldViewTop)
        newPhoneTopContrains.constant=CGFloat(NewViewTop)
        newPhoneLeadingConstrain.constant=CGFloat(NewViewLeading)
        NewPhoneTextLeadingConstrain.constant=CGFloat(textConstrain)
        NewTextBottomConstrain.constant=CGFloat(textConstrain)
        OldTextBottomConstrain.constant=CGFloat(textConstrain)
        OldPhoneTextConstrainLeading.constant=CGFloat(textConstrain)
   
        NewTextArrowBottomConstrain.constant=CGFloat(textConstrain+3)
        NewTextArrowRightConstrain.constant=CGFloat(arrowConstrain)
        OldTextArrowRightConstrain.constant=CGFloat(arrowConstrain)
        OldTextArrowBottom.constant=CGFloat(textConstrain+3)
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
        //NewPhone
        if (segue.identifier == "ViewControllerToQrCode"){
            if let controller = segue.destination as? QrCodeScannerViewController
            {
                if self.hereToQrCodeNewOrOld == Constants.NewPhone{
                    controller.checkForDestination = Constants.NewPhone
                }else if self.hereToQrCodeNewOrOld == Constants.OldPhone {
                    controller.checkForDestination = Constants.OldPhone
                }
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
                self.hereToQrCodeNewOrOld = Constants.OldPhone
                performSegue(withIdentifier: "ViewControllerToQrCode", sender: self)
            }
            if NewPhoneView == touch.view{
                self.hereToQrCodeNewOrOld = Constants.NewPhone
                performSegue(withIdentifier: "ViewControllerToQrCode", sender: self)
       
            }
            if AboutAppView == touch.view{
               
                performSegue(withIdentifier: "ViewToAbout", sender: self)
            }
            if HowToUseAppView == touch.view{
               
                performSegue(withIdentifier: "ViewToHow1", sender: self)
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
                if(location.x>0 && location.x<10){
                    
                    isHamburgerMenuStart=true
                    beginPoint = location.x                }
                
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
                
                if (differenceFromBeginPoint>0 && differenceFromBeginPoint<270)
                {
                    difference = differenceFromBeginPoint
                    self.SideNavigationCordinate.constant = -differenceFromBeginPoint
                    self.SideNavigationBackground.alpha = 0.4-(0.4*differenceFromBeginPoint/280)
                    
                }
            }
        }else{
            print("touchesMovedFalse")
            if let touch = touches.first
            {
                let location = touch.location(in: SideNavigationBackground)
                let differenceFromAlphaPoint = beginPoint - location.x
                if(location.x==0 || isHamburgerMenuStart){
                    isHamburgerMenuStart=true
                    let differenceFromBeginPoint = -270 + location.x
                    
                    
                    
                    if (location.x>0.0 && location.x < 270)
                    {
                        print(location.x)
                        difference = differenceFromBeginPoint
                        self.SideNavigationCordinate.constant = +differenceFromBeginPoint
                        self.SideNavigationBackground.alpha = 0.4-(0.4*differenceFromAlphaPoint/280)
                        
                        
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


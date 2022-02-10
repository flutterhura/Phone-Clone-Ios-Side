//
//  SideNavigationViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 08/09/2021.
//

import UIKit
import StoreKit

protocol SideNavigationViewControllerDelegate {
    func HideSideNavigation()
}
class SideNavigationViewController: UIViewController {
 
    var delegate : SideNavigationViewControllerDelegate?
    
    @IBOutlet weak var PhoneCloneText: UILabel!
    @IBOutlet weak var TransferAllData: UILabel!

    @IBOutlet weak var RateUsText: UILabel!
    @IBOutlet weak var ShareTextData: UILabel!
    @IBOutlet weak var AboutTextData: UILabel!
    @IBOutlet weak var PrivacyPolicyTextData: UILabel!
    
    @IBOutlet weak var rateUsView: UIView!
    @IBOutlet weak var shareUsView: UIView!
    @IBOutlet weak var aboutUsView: UIView!
    @IBOutlet weak var privacyPolicyView: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        ScreenSizesAll()
    
        // Do any additional setup after loading the view.
    }
    
    @IBAction func SideNavigationButton(_ sender: UIButton) {
        self.delegate?.HideSideNavigation()
        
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
            textSizes(phoneClone: 32, transfer: 16, PrefHistory: 22, rsap: 22)
        }    // ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                    self.view.frame.width == 810) {
            textSizes(phoneClone: 30, transfer: 16, PrefHistory: 20, rsap: 20)
        }   // ipad pro 9.7 , ipad air 2, ipad mini 4
        else if (self.view.frame.width == 768) {
            textSizes(phoneClone: 30, transfer: 16, PrefHistory: 20, rsap: 20)
        }
    }
    func textSizes(phoneClone:Float,transfer:Float,PrefHistory:Float,rsap:Float) {
        PhoneCloneText.font = UIFont(name: PhoneCloneText.font.fontName, size: CGFloat(phoneClone))
        TransferAllData.font = UIFont(name: TransferAllData.font.fontName, size: CGFloat(transfer))

    
        RateUsText.font = UIFont(name: RateUsText.font.fontName, size: CGFloat(rsap))
        ShareTextData.font = UIFont(name: ShareTextData.font.fontName, size: CGFloat(rsap))
        AboutTextData.font = UIFont(name: AboutTextData.font.fontName, size: CGFloat(rsap))
        PrivacyPolicyTextData.font = UIFont(name: PrivacyPolicyTextData.font.fontName, size: CGFloat(rsap))
    
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = touches.first
        {
            if rateUsView == touch.view{
                rateApp()
            }
            if aboutUsView == touch.view{
                performSegue(withIdentifier: "sideNavigationToAbout", sender: self)
            }
            if privacyPolicyView == touch.view{
                guard let url = URL(string: Constants.privacyPolicyLink) else { return }
                UIApplication.shared.open(url)
            }
            if shareUsView == touch.view{
                if let name = URL(string: Constants.appLink), !name.absoluteString.isEmpty {
                  let objectsToShare = [name]
                  let activityVC = UIActivityViewController(activityItems: objectsToShare, applicationActivities: nil)
                  self.present(activityVC, animated: true, completion: nil)
                } else {
                  // show alert for not available
                }
            }
            
        }
    }
    func rateApp() {
        if #available(iOS 10.3, *) {
            SKStoreReviewController.requestReview()

        } else if let url = URL(string: Constants.appLink) {
            if #available(iOS 10, *) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)

            } else {
                UIApplication.shared.openURL(url)
            }
        }
    }
}

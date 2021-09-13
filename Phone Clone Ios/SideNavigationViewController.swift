//
//  SideNavigationViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 08/09/2021.
//

import UIKit

protocol SideNavigationViewControllerDelegate {
    func HideSideNavigation()
}
class SideNavigationViewController: UIViewController {
    var delegate : SideNavigationViewControllerDelegate?
    
    @IBOutlet weak var PhoneCloneText: UILabel!
    @IBOutlet weak var TransferAllData: UILabel!
    @IBOutlet weak var PrefernceText: UILabel!
    @IBOutlet weak var HistoryTextView: UILabel!
    @IBOutlet weak var RateUsText: UILabel!
    @IBOutlet weak var ShareTextData: UILabel!
    @IBOutlet weak var AboutTextData: UILabel!
    @IBOutlet weak var PrivacyPolicyTextData: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
        ScreenSizesAll()         // Do any additional setup after loading the view.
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
        PrefernceText.font = UIFont(name: PrefernceText.font.fontName, size: CGFloat(PrefHistory))
        HistoryTextView.font = UIFont(name: HistoryTextView.font.fontName, size: CGFloat(PrefHistory))
    
        RateUsText.font = UIFont(name: RateUsText.font.fontName, size: CGFloat(rsap))
        ShareTextData.font = UIFont(name: ShareTextData.font.fontName, size: CGFloat(rsap))
        AboutTextData.font = UIFont(name: AboutTextData.font.fontName, size: CGFloat(rsap))
        PrivacyPolicyTextData.font = UIFont(name: PrivacyPolicyTextData.font.fontName, size: CGFloat(rsap))
    
    }
}

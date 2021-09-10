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
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    
    @IBAction func SideNavigationButton(_ sender: UIButton) {
        self.delegate?.HideSideNavigation()
        print("gert")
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
            
        }    // ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                    self.view.frame.width == 810) {
        }   // ipad pro 9.7 , ipad air 2, ipad mini 4
        else if (self.view.frame.width == 768) {}
    }
}

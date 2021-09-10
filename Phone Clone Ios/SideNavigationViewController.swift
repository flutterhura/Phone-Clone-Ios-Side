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
    

}

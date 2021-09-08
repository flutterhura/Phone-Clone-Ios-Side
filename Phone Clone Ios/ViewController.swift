//
//  ViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 03/09/2021.
//

import UIKit
import Lottie

class ViewController: UIViewController {
    
    @IBOutlet weak var SideNavigationCordinate: NSLayoutConstraint!
    
    @IBOutlet weak var PhoneAnimationLottie: AnimationView!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        LoadLottieAnimation()
        // Do any additional setup after loading the view.
    }
    
    
    func LoadLottieAnimation() {
        PhoneAnimationLottie.loopMode = .loop
        PhoneAnimationLottie.play()
        
    }
    
    
    
    
    //    @IBAction func openNewScren(_ sender: UIButton) {
    //   performSegue(withIdentifier: "moveToWardsSelected", sender: self)
    //    }
    //
    @IBAction func ButtonSideNavigation(_ sender: UIButton) {
        SideNavigationCordinate.constant = 0
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        
    }
    
}


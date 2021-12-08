//
//  SplashScreenViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 20/11/2021.
//

import UIKit

class SplashScreenViewController: UIViewController {
    
    @IBOutlet weak var gifPhoneCloneImage: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()
        let screenSize: CGFloat = UIScreen.main.bounds.width
        Constants.screenSize = screenSize
        let imageGif = UIImage.gifImageWithName("green")
        gifPhoneCloneImage.image = imageGif
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 5) {
            self.performSegue(withIdentifier: "SplashToMainScreen", sender: self)
        }
        
    }
    
    
    
    
}

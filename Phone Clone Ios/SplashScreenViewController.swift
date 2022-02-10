//
//  SplashScreenViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 20/11/2021.
//

import UIKit

class SplashScreenViewController: UIViewController, AppOpenAdManagerDelegate{
    /// Number of seconds remaining to show the app open ad.
    /// This simulates the time needed to load the app.
    var secondsRemaining: Int = 5
    /// The countdown timer.
    var countdownTimer: Timer?
    /// Text that indicates the number of seconds left to show an app open ad.


    @IBOutlet weak var gifPhoneCloneImage: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()
        AppOpenAdManager.shared.appOpenAdManagerDelegate = self
        
           startTimer()
        let screenSize: CGFloat = UIScreen.main.bounds.width
        Constants.screenSize = screenSize
        let imageGif = UIImage.gifImageWithName("green")
        gifPhoneCloneImage.image = imageGif
       
        
    }

//    func startTimer() {
//        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 5) {
//            self.performSegue(withIdentifier: "SplashToMainScreen", sender: self)
//        }
//    }

    func startTimer() {
      countdownTimer = Timer.scheduledTimer(
        timeInterval: 1.0,
        target: self,
        selector: #selector(SplashScreenViewController.decrementCounter),
        userInfo: nil,
        repeats: true)
    }

    func startMainScreen() {
      let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
      let mainViewController = mainStoryBoard.instantiateViewController(
        withIdentifier: "MainStoryBoard")
      present(mainViewController, animated: true) {
        self.dismiss(animated: false) {
          // Find the keyWindow which is currently being displayed on the device,
          // and set its rootViewController to mainViewController.
          let keyWindow = UIApplication.shared.windows.first(where: { $0.isKeyWindow })
          keyWindow?.rootViewController = mainViewController
        }
      }
    }
    func appOpenAdManagerAdDidComplete(_ appOpenAdManager: AppOpenAdManager) {
      startMainScreen()
    }
    
    @objc func decrementCounter() {
      secondsRemaining -= 1
      if secondsRemaining > 0 {

      } else {

        countdownTimer?.invalidate()
        AppOpenAdManager.shared.showAdIfAvailable(viewController: self)
      }
    }

}







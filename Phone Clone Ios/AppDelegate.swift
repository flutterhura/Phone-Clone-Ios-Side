//
//  AppDelegate.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 03/09/2021.
//

import UIKit
import GoogleMobileAds

@main
class AppDelegate: UIResponder, UIApplicationDelegate, GADFullScreenContentDelegate {

    var appOpenAd: GADAppOpenAd?
    var loadTime = Date()
    var window: UIWindow?
       
    func application(
      _ application: UIApplication,
      didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
      // Initialize Google Mobile Ads SDK.
      GADMobileAds.sharedInstance().start(completionHandler: nil)
      // Although the Google Mobile Ads SDK might not be fully initialized at this point,
      // we should still load the app open ad so it becomes ready to show when the splash
      // screen dismisses.
      AppOpenAdManager.shared.loadAd()
      return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
      let rootViewController = application.windows.first(
        where: { $0.isKeyWindow })?.rootViewController
      if let rootViewController = rootViewController {
        // Do not show app open ad if the current view controller is SplashViewController.
        if rootViewController is ViewController {
            AppOpenAdManager.shared.showAdIfAvailable(viewController: rootViewController)
        }
        
      }
    }
    
}


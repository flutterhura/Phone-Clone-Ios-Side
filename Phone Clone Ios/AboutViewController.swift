//
//  AboutViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 11/09/2021.
//

import UIKit

class AboutViewController: UIViewController {

    @IBOutlet weak var toolbarText: UILabel!
    @IBOutlet weak var aboutText: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
        ScreenSizesAll()        // Do any additional setup after loading the view.
    }
    
    @IBAction func GoBackAbout(_ sender: UIButton) {
        dismiss(animated: false)
    }
    func ScreenSizesAll() {
        // iphone 5s,SE screen width 320
        if (self.view.frame.width == 320) {
            TextSize(title: 14, AboutText: 11)
        }    // iphone 6,6s,7,etc width 375 390 iphone 12
        else if (self.view.frame.width == 375 || self.view.frame.width == 390)
        {
            TextSize(title: 16, AboutText: 13)
        }   // iphone 7 plus, 8 plus, xs max,etc width 414
        else if (self.view.frame.width == 414 || self.view.frame.width == 428 || self.view.frame.width == 476) {
            TextSize(title: 18, AboutText: 15)
        }
        // ipad pro 9.7 , ipad air 2, ipad mini 4
       else if (self.view.frame.width == 768) {
        TextSize(title: 24, AboutText: 21)
       }// ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                    self.view.frame.width == 810) {
            TextSize(title: 25, AboutText: 22)
        } // ipad pro 12.9
        else if (self.view.frame.width == 1024) {
            TextSize(title: 30, AboutText: 27)
        }
    }
    func TextSize(title:Float,AboutText:Float)  {
        toolbarText.font = UIFont(name: toolbarText.font.fontName, size: CGFloat(title))
        aboutText.font = UIFont(name: aboutText.font.fontName, size: CGFloat(AboutText))
    }
}

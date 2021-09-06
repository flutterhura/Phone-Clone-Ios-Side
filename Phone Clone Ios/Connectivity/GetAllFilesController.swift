//
//  GetAllFilesController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 03/09/2021.
//

import UIKit

class GetAllFilesController: UIViewController {

    @IBOutlet weak var buttonSent: UIButton!
    @IBOutlet weak var imageView: UIView!
    @IBOutlet weak var videosView: UIView!
    @IBOutlet weak var documentViews: UIView!
    @IBOutlet weak var audioView: UIView!
    @IBOutlet weak var contectsView: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        buttonSent.layer.cornerRadius = 10.0
        
        imageView.layer.cornerRadius = 12.0
        imageView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        imageView.layer.borderWidth = 3
        
        videosView.layer.cornerRadius = 12.0
        videosView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        videosView.layer.borderWidth = 3
        
        documentViews.layer.cornerRadius = 12.0
        documentViews.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        documentViews.layer.borderWidth = 3
        
        audioView.layer.cornerRadius = 12.0
        audioView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        audioView.layer.borderWidth = 3
        
        contectsView.layer.cornerRadius = 12.0
        contectsView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        contectsView.layer.borderWidth = 3
        
        // Do any additional setup after loading the view.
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


}

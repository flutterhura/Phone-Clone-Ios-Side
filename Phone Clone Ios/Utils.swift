//
//  Utils.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 01/11/2021.
//

import Foundation
import UIKit
class Utils {
    static func converByteToHumanReadable(bytes:Int64) -> String {
         let formatter:ByteCountFormatter = ByteCountFormatter()
         formatter.countStyle = .binary

         return formatter.string(fromByteCount: Int64(bytes))
     }

    static func fileMetaData(fileUrl : URL) -> String
    {
        return fileUrl.lastPathComponent + ":" + String(fileUrl.fileSize) + ":" + fileUrl.path
    }
}
extension UIViewController{
    func showAlert(title:String,msg:String,handlerOK:((UIAlertAction) -> Void)?){
        let alert = UIAlertController(title: title, message: msg, preferredStyle: .alert)
        let action = UIAlertAction(title: "OK", style: .cancel, handler: handlerOK)
        alert.addAction(action)
        DispatchQueue.main.async {
            self.present(alert, animated: true, completion: nil)
        }
    }
    func showAlert(title:String,msg:String,handlerOK:((UIAlertAction) -> Void)?,handlerNo:((UIAlertAction) -> Void)?){
        let alert = UIAlertController(title: title, message: msg, preferredStyle: .alert)
        let actionOk = UIAlertAction(title: "Yes", style: .default, handler: handlerOK)
        let actionNo = UIAlertAction(title: "No", style: .cancel, handler: handlerNo)
        
        alert.addAction(actionOk)
        alert.addAction(actionNo)
        DispatchQueue.main.async {
            self.present(alert, animated: true, completion: nil)
        }
    }
}

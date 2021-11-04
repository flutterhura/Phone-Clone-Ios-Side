//
//  Utils.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 01/11/2021.
//

import Foundation
class Utils {
    static func bytesToMbs(bytes : Int64) -> String {
        var conversion :Float?
        
               if (bytes < 1024) {
                conversion = Float(bytes)
                return String(format: "%.1f",conversion!) + " Bytes"
               } else if (bytes < 1048576) {
                conversion = Float(bytes) / 1024;
                return String(format: "%.1f",conversion!) + " KB"
               } else if (bytes < 1073741824) {
                conversion = Float(bytes) / 1048576;
                return String(format: "%.1f",conversion!) + " MB"
               } else {
                conversion = Float(bytes) / 1073741824;
                return String(format: "%.1f",conversion!) + " GB"
               }
    }
}

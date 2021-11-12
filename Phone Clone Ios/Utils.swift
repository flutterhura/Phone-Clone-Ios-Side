//
//  Utils.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 01/11/2021.
//

import Foundation
class Utils {
    static func bytesToMbs(bytes : Int64) -> String {
        var conversion :Double?
        
               if (bytes < 1024) {
                conversion = Double(bytes)
                return String(format: "%.1f",conversion!) + " Bytes"
               } else if (bytes < 1048576) {
                conversion = Double(bytes) / 1024;
                return String(format: "%.1f",conversion!) + " KB"
               } else if (bytes < 1073741824) {
                conversion = Double(bytes) / 1048576;
                return String(format: "%.1f",conversion!) + " MB"
               } else {
                conversion = Double(bytes) / 1073741824;
                return String(format: "%.1f",conversion!) + " GB"
               }
    }
    static func fileMetaData(fileUrl : URL) -> String
    {
        return fileUrl.lastPathComponent + ":" + String(fileUrl.fileSize) + ":" + fileUrl.path
    }
}

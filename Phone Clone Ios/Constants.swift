//
//  Constants.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 16/10/2021.
//

import Foundation
class Constants{
    static let FileMetaData : UInt8 = 3
    static let FilePathIsComming : UInt8 = 4
    static let FileRecived : Int8 = 5
    static let numberOfFiles : UInt8 = 6
    static let complete : UInt8 = 7
    
    static let FileIsComming : UInt8 = 10
    
    static let serviceName : String = "phoneClone"
    static let androidTotalStorageType : UInt8 = 1
    static let totalStorageOfIos: Int8 = 2

    // file types
    static let fileTypeImage : UInt8 = 11
    static let fileTypeVideo : UInt8 = 12
    static let fileTypeAudio : UInt8 = 13
    static let fileTypeDocuments : UInt8 = 14
    static let fileTypeFolder : UInt8 = 15
    static let imageFolder : String = "Images"
    static let videoFolder : String = "Videos"
    static let audioFolder : String = "Audios"
    static let documentsFolder : String = "Documents"
    // file reciving from android
    
    static let readyToReciveAFile : Int8 = 16
    static let readyFileSocketFromAndroid : UInt8 = 17
    
    // new phone and old phone
    
    static let NewPhone : Character = "n"
    static let OldPhone : Character = "o"
    
}

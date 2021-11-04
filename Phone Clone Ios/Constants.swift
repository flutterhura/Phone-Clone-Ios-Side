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
    static let fileRecivingTypeImage : UInt8 = 11
    static let fileRecivingTypeVideo : UInt8 = 12
    static let fileRecivingTypeAudio : UInt8 = 13
    static let fileRecivingTypeDocuments : UInt8 = 14
    
    static let imageFolder : String = "Images"
    static let videoFolder : String = "Videos"
    static let audioFolder : String = "Audios"
    static let documentsFolder : String = "Documents"
}

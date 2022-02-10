//
//  Constants.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 16/10/2021.
//
import UIKit
import Foundation

class Constants{
    static let FileMetaData : UInt8 = 3
    static let FilePathIsComming : UInt8 = 4
    static let FileRecived : Int8 = 5
    static let numberOfFiles : UInt8 = 6
    static let complete : UInt8 = 7
    static let FolderType : UInt8 = 8
    
    static let FileIsComming : UInt8 = 10
    
    static let serviceName : String = "phoneClone"
    static let androidTotalStorageType : UInt8 = 1
    static let totalStorageOfIos: Int8 = 2
    
    // file types
    static let fileTypeImage : UInt8 = 11
    static let fileTypeVideo : UInt8 = 12
    static let fileTypeAudio : UInt8 = 13
    static let fileTypeDocuments : UInt8 = 14
    
    static let imageFolder : String = "Images"
    static let videoFolder : String = "Videos"
    static let audioFolder : String = "Audios"
    static let documentsFolder : String = "Documents"
    // file reciving from android
    
    static let readyToReciveAFile : Int8 = 16
    static let readyFileSocketFromAndroid : UInt8 = 17
    
    
    // click from android and iphone
    
    static let oldClick :UInt8 = 20
    static let newClick :UInt8 = 21
    // sent iphone storage agin to android
    static let sentMsgAgainToAndroid :UInt8 = 22
    // screen width
    static var screenSize: CGFloat?
    // ssid
    static var ssid: String?
    // ads
    static var intersitialTestId: String = "ca-app-pub-3940256099942544/4411468910"
    
    static var intersitialId: String = "ca-app-pub-1287711503176079/7059974662"

    
    static var bannerTestId: String = "ca-app-pub-3940256099942544/2934735716"
    static var openAdd: String = "ca-app-pub-1287711503176079/8181484643"
    static var openAddTest: String = "ca-app-pub-3940256099942544/5662855259"
    
    static var bannerId: String = "ca-app-pub-1287711503176079/3559713356"
    static var appId : String =  "1601949292"
    static var appLink : String = "https://apps.apple.com/us/app/phone-clone-smart-switch-phone/id1601949292"
    
    static var privacyPolicyLink = "https://sites.google.com/view/phone-clone-privacy-policy/home"
}

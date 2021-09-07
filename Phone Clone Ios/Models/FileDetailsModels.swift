//
//  FileDetailsModels.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 07/09/2021.
//

import Foundation
class FileDetailsModel {
    
    var FileName: String?
    var FilePath: String?
    var FileSize: String?
    var FileType: String?

    init(FileName: String? , FilePath: String?, FileSize: String?, FileType: String?) {
        self.FileName = FileName
        self.FilePath = FilePath
        self.FileSize = FileSize
        self.FileType = FileType
    }
    
    
}

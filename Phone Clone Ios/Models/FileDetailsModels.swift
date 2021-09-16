//
//  FileDetailsModels.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 07/09/2021.
//

import Foundation
class FileDetailsModel {
    
    var FileName: String?
    var FilePath: URL?
    var FileSize: Int?
    var FileType: String?

    init(FileName: String? , FilePath: URL?, FileSize: Int?, FileType: String?) {
        self.FileName = FileName
        self.FilePath = FilePath
        self.FileSize = FileSize
        self.FileType = FileType
    }
    func getPath() -> URL{
        return self.FilePath!
    }
    
}

//
//  ReciveFilesViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 16/10/2021.
//

import UIKit
import NetworkExtension

class ReciveFilesViewController: UIViewController {
    // these 2 variables are for the stream of socket
    
    var host: String?
    var port: Int?
    var numberOfFilesRecived = 0
    var connectionRequest = 0
    var phoneFreeStorage: Int64 = 0
    var currentConnectedIp: String?
    var endOfFile = false
    var folderUrl : URL?
    
    var firstMsgFlops = false
    var msgFromUser = ""
    //this variable is for checking the file is comming or not
    var fileIsComming : Bool = false
    var metaDataRecives : Bool = false
    var tellAndroidReadyness : Bool = false
    var fileCommingFileTime : Bool = false
    var fileMetaData: [String]?
    var counterDelegate = 0
    var fileURL : URL?
    var fileInputStream :InputStream?
    var fileOutputStream :OutputStream?
    var inComingFileType :String?
    var sizeOfCommingData:Int64 = 0
    
    var fileCorrepted = true
    var portFile : Int32?
    var fileStatus = 0
    var totalStorage : Int64?
    var usedStorage : Int64?
    var fileConnectionRequest = 0
    var recingFilesSize = 0
    var numberOfFiles : Int32 = 0
    var fileIsComingFirstTime = false
    
    @IBOutlet weak var totalData: UILabel!
    @IBOutlet weak var recivingDataProgressUI: UIView!
    @IBOutlet weak var totalProgressBar: SemiCircleProgress!
    
    @IBOutlet weak var userProgressBar: SemiCircleProgress!
    
    @IBOutlet weak var totalDataToTop: NSLayoutConstraint!
    @IBOutlet weak var barSpaceToTotalData: NSLayoutConstraint!
    
    @IBOutlet weak var progressBarView: UIView!
    
    @IBOutlet weak var inCommingDataProgress: UIProgressView!
    
    @IBOutlet weak var dataRecivedInMb: UILabel!
    @IBOutlet weak var recivingPersentage: UILabel!
    var iosMsgConter = 0;
    //reciving file size
    var recivingFileSize = 0
    var counterOfLoop = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        UIApplication.shared.isIdleTimerDisabled = true
        
        self.userProgressBar.isHidden = true
        self.recivingDataProgressUI.isHidden = true
        self.inCommingDataProgress.layer.cornerRadius = 10
        self.inCommingDataProgress.clipsToBounds = true
        
        phoneFreeStorage = UIDevice.current.freeDiskSpaceInBytes
        totalStorage = UIDevice.current.totalDiskSpaceInBytes
        usedStorage = UIDevice.current.usedDiskSpaceInBytes
        
        let persentage = Float(usedStorage!) / Float(totalStorage!)
        print("persentage \(persentage)")
        totalProgressBar.setProgress(progress: CGFloat(persentage), animated: true)
        
        totalProgressBar.progressShapeColor = UIColor(named: "appMainColor")!
        totalProgressBar.backgroundShapeColor = UIColor(named: "progressColor")!
        
        totalProgressBar.titleColor = UIColor.black
        totalProgressBar.percentColor = UIColor.black
        totalProgressBar.spaceDegree = 70
        totalProgressBar.lineWidth = 8
        totalProgressBar.orientation = .bottom
        totalProgressBar.lineCap = .round
        totalProgressBar.fontPersentage = UIFont(name: "Poppins", size: 14)!
        totalProgressBar.fonttitle = UIFont(name: "Poppins", size: 12)!
        totalProgressBar.title = "Used Data"
        totalProgressBar.percentLabelFormat = "%.1f%%"
        Comunicator.shared.connectionDelegate = self
        Comunicator.shared.MsgDelegate = self
    }
    func progressnCommingDataSemiBar(persent :CGFloat)  {
        self.userProgressBar.isHidden = false
        userProgressBar.setProgress(progress: persent, animated: true)
        userProgressBar.progressShapeColor = UIColor(named: "orangeProgressTrack")!
        userProgressBar.backgroundShapeColor = UIColor(named: "progressColor")!
        userProgressBar.titleColor = UIColor.black
        userProgressBar.percentColor = UIColor.black
        userProgressBar.spaceDegree = 70
        userProgressBar.lineWidth = 8
        userProgressBar.orientation = .bottom
        userProgressBar.lineCap = .round
        userProgressBar.fontPersentage = UIFont(name: "Poppins", size: 14)!
        userProgressBar.fonttitle = UIFont(name: "Poppins", size: 12)!
        userProgressBar.title = "Data Situation After Reception"
        userProgressBar.percentLabelFormat = "%.1f%%"
    }
    
    @IBAction func GoBackButton(_ sender: Any) {
        showAlert(title: "Warning", msg: "Are you sure to turn off", handlerOK: {
            action in
            Comunicator.shared.inputstream?.close()
            Comunicator.shared.outputstream?.close()
            NEHotspotConfigurationManager.shared.removeConfiguration(forSSID: Constants.ssid!)
            self.performSegue(withIdentifier: "recivingFromAndroidToMain", sender: self)
            
        },handlerNo: {_ in
            
        })
    }
    //make network in ios and android using stream
    // or with other device using sockets
    
    func MakeFileSocketConnection(){
        self.fileConnectionRequest += 1
        Stream.getStreamsToHost(withName: currentConnectedIp!, port: Int(portFile!), inputStream: &fileInputStream, outputStream: &fileOutputStream)
        fileOutputStream!.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
        fileOutputStream!.open()
        fileInputStream!.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
        fileInputStream!.open()
        fileInputStream?.delegate = self as? StreamDelegate
        fileOutputStream?.delegate = self as? StreamDelegate
        
    }
    
    func FileInCommingProgress() {
        UIView.animateKeyframes(withDuration: 1, delay: 0.0, options: [], animations: {
            self.totalData.transform = self.totalData.transform.translatedBy( x: 0.0, y: -25.0  )
            self.progressBarView.transform = self.totalData.transform.translatedBy( x: 0.0, y: -25.0  )
            self.recivingDataProgressUI.transform = self.totalData.transform.translatedBy( x: 0.0, y: -45.0  )
        }, completion: {_ in
            print("Completed")
            self.recivingDataProgressUI.isHidden = false
        })
    }
    
}

extension ReciveFilesViewController : StreamDelegate {
    
    func makeFolderTree(mainFolder : String) ->URL {
        var countOfMeta = 2
        
        print("count of meta data\(fileMetaData?.count)")
        var filePath = fileMetaData![countOfMeta].components(separatedBy: "/")
        print("file path \(filePath)")
        var count = 4
        var folderPath :URL?
        let fileManager = FileManager.default
        let documentsFolder = try! fileManager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
        var folderURL = documentsFolder.appendingPathComponent(mainFolder)
        print("main folder \(mainFolder)")
        
        var folderExists = (try? folderURL.checkResourceIsReachable()) ?? false
        do {
            if !folderExists {
                try fileManager.createDirectory(at: folderURL, withIntermediateDirectories: false)
                while true {
                    if filePath.count == 5 {
                        break
                    }
                    print("else count \(count) pathLenth \(filePath.count)")
                    if count == filePath.count - 2 {
                        folderURL.appendPathComponent(filePath[count])
                        folderExists = (try? folderURL.checkResourceIsReachable()) ?? false
                        if !folderExists {
                            try fileManager.createDirectory(at: folderURL, withIntermediateDirectories: false)
                        }
                        break
                    }else{
                        folderURL.appendPathComponent(filePath[count])
                        folderExists = (try? folderURL.checkResourceIsReachable()) ?? false
                        if !folderExists {
                            try fileManager.createDirectory(at: folderURL, withIntermediateDirectories: false)
                        }
                    }
                    count += 1
                }
            }else{
                while true {
                    print("else count \(count) pathLenth \(filePath.count)")
                    if filePath.count == 5 {
                        break
                    }
                    if count == filePath.count - 2 {
                        folderURL.appendPathComponent(filePath[count])
                        folderExists = (try? folderURL.checkResourceIsReachable()) ?? false
                        if !folderExists {
                            try fileManager.createDirectory(at: folderURL, withIntermediateDirectories: false)
                        }
                        break
                    }else{
                        folderURL.appendPathComponent(filePath[count])
                        folderExists = (try? folderURL.checkResourceIsReachable()) ?? false
                        if !folderExists {
                            try fileManager.createDirectory(at: folderURL, withIntermediateDirectories: false)
                        }
                    }
                    count += 1
                }
            }
        }
        catch let error{
            print(error)
        }
        return folderURL
    }
    func writeToFile(data: Data, fileName: String,folderURL:URL){
        // here we are geting the folder name and its path to save further in the folder
        
        fileURL = folderURL.appendingPathComponent(fileName)
        let fileManager = FileManager.default
        if fileManager.fileExists(atPath: fileURL!.path) {
            if self.fileIsComingFirstTime{
                do{
                    try fileManager.removeItem(atPath: fileURL!.path)
                    print("file removed \(fileURL!.path)")
                    self.fileIsComingFirstTime = false
                    do{
                        try data.write(to: fileURL!, options: .atomic)
                        print("first time")
                    }catch {
                        print("Unable to write in new file.")
                    }
                }catch let error {
                    print("error occurred, here are the details:\n \(error)")
                }
            }else{
                
                if let fileHandle = FileHandle(forWritingAtPath: fileURL!.path) {
                    //  seekToEndOfFile, writes data at the last of file(appends not override)
                    fileHandle.seekToEndOfFile()
                    fileHandle.write(data)
                    
                    fileHandle.closeFile()
                    print("close here")
                    print("write")
                }
                else {
                    print("Can't open file to write.")
                }
            }
            
        }
        else {
            // if file does not exist write data for the first time
            do{
                self.fileIsComingFirstTime = false
                try data.write(to: fileURL!, options: .atomic)
                print("first time")
            }catch {
                print("Unable to write in new file.")
            }
        }
        
        
        
        
    }
    
    func stream(_ aStream: Stream, handle eventCode: Stream.Event)
    {
        print("we are in delegate method")
        print("EventCode = \(eventCode)")
        switch (eventCode)
        {
        case Stream.Event.openCompleted:
            
            break
        case Stream.Event.errorOccurred:
            
            if aStream === self.fileInputStream {
                //                print("error occure on the file socket")
                //                if self.fileConnectionRequest < 3{
                //                    print("ip \(self.host!) port \(self.port!)")
                //                    print("connection request \(self.connectionRequest)")
                //                    self.MakeFileSocketConnection()
                //                }
            }
            print("Input : Error Occurred\n")
            break
            
        case Stream.Event.endEncountered:
            
            if aStream === self.fileOutputStream{
                
                print("file = endEncountered mean socket is closed\n")
            }
            if aStream === self.fileInputStream{
                numberOfFilesRecived += 1
                print("file = endEncountered mean socket input is closed\n")
                print("file = endEncountered mean socket input is closed\n")
                self.fileMetaData?.removeAll()
                self.metaDataRecives = false
                
                print("numberOfFilesRecived = \(numberOfFilesRecived)")
            }
            
            break
            
        case Stream.Event.hasSpaceAvailable:
            
            print("1Input = hasSpaceAvailable\n")
            break
            
        case Stream.Event.hasBytesAvailable:
            
            if aStream === self.fileOutputStream {
                print("file outputstrem have data")
            }
            if aStream === self.fileInputStream {
                let countOfBytes = 4096
                if metaDataRecives {
                    
                    var lengthOfFile = 0
                    var buffer = [UInt8](repeating: 0, count: countOfBytes) //this breaks the bytes into groups of 4 bytes each
                    let getBytes = BlockOperation()
                    getBytes.qualityOfService = .utility
                    getBytes.addExecutionBlock {
                        lengthOfFile = (self.fileInputStream?.read(&buffer, maxLength:countOfBytes))!
                        print("le \(lengthOfFile)")
                    }
                    let writeFile = BlockOperation()
                    writeFile.qualityOfService = .utility
                    writeFile.addExecutionBlock {
                        print("in the write")
                        if(lengthOfFile > 0){
                            
                            var dataa:Data
                            if(lengthOfFile < countOfBytes){
                                dataa = Data(bytes: buffer.dropLast(countOfBytes-lengthOfFile))
                                
                                print("count \(dataa.count)")
                            }else{
                                dataa = Data(bytes: buffer)
                            }
                            self.recivingFileSize = self.recivingFileSize + dataa.count
                            if self.counterDelegate == 0 {
                                self.folderUrl = self.makeFolderTree(mainFolder: self.inComingFileType!)
                                self.writeToFile(data: dataa, fileName: self.fileMetaData![0],folderURL: self.folderUrl!)
                            }else{
                                
                                self.writeToFile(data: dataa, fileName: self.fileMetaData![0],folderURL: self.folderUrl!)
                            }
                            self.counterDelegate += 1
                            if self.counterDelegate % 50 == 0{
                                self.recingFilesSize = self.recingFilesSize + self.recivingFileSize
                                var persentage = Float(self.recingFilesSize) / Float(self.sizeOfCommingData)
                                DispatchQueue.main.async {
                                    self.inCommingDataProgress.progress = persentage
                                    persentage = persentage * 100
                                    self.recivingPersentage.text = "\( String(format: "%.1f", persentage)) %"
                                    self.dataRecivedInMb.text = "\(Utils.converByteToHumanReadable(bytes: Int64(self.recingFilesSize))) / \(Utils.converByteToHumanReadable(bytes: self.sizeOfCommingData))"
                                    
                                }
                                self.recivingFileSize = 0
                            }
                            print("\(self.counterDelegate) bytes name \(self.inComingFileType)")
                            
                        } else if lengthOfFile < 0{
                            print("error")
                        }else if lengthOfFile == 0 {
                            self.endOfFile = true
                            print("End Of File")
                        }
                    }
                    let runTask = OperationQueue()
                    runTask.maxConcurrentOperationCount = 1
                    runTask.addOperations([getBytes,writeFile], waitUntilFinished: true)
                    runTask.addBarrierBlock(
                        {
                            buffer.removeAll()
                            do{
                                
                                if !self.fileMetaData!.isEmpty {
                                    do{
                                        let resources = try self.fileURL?.resourceValues(forKeys:[.fileSizeKey])
                                        let fileSize = resources?.fileSize!
                                        let incommingFile :Int = Int(self.fileMetaData![1])!
                                        print("incoming \(incommingFile) file \(fileSize) ")
                                        if  incommingFile == fileSize {
                                            self.fileCorrepted = false
                                            runTask.cancelAllOperations()
                                            print("File Recived")
                                            self.numberOfFilesRecived+=1
                                            print("file = endEncountered mean socket input is closed\n")
                                            print("file = endEncountered mean socket input is closed\n")
                                            self.fileMetaData?.removeAll()
                                            self.metaDataRecives = false
                                            self.recingFilesSize = self.recingFilesSize + self.recivingFileSize
                                            var persentage = Float(self.recingFilesSize) / Float(self.sizeOfCommingData)
                                            
                                            DispatchQueue.main.async {
                                                if self.sizeOfCommingData == self.recivingFileSize{
                                                    self.performSegue(withIdentifier: "fileRecivingToDone", sender: self)
                                                }
                                                self.inCommingDataProgress.progress = persentage
                                                persentage = persentage * 100
                                                self.recivingPersentage.text = "\( String(format: "%.1f", persentage)) %"
                                                self.dataRecivedInMb.text = "\(Utils.converByteToHumanReadable(bytes: Int64(self.recingFilesSize))) / \(Utils.converByteToHumanReadable(bytes: self.sizeOfCommingData))"
                                                
                                            }
                                            print("numberOfFilesRecived = \(self.numberOfFilesRecived)")
                                            var type :Int8 = 5
                                            withUnsafePointer(to: type) {
                                                let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
                                                self.fileOutputStream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
                                                // INT 8 SENT ONLY ONE BYTE
                                            }
                                        }
                                    }catch{}
                                    
                                }
                                
                            }
                            catch let error{
                                print("error \(error)")
                            }
                        })
                    
                    print("loop completed \(endOfFile)")
                }
                else {
                    var buffer = [UInt8](repeating: 0, count: 1) //this breaks the bytes into groups of 4 bytes each
                    let length = fileInputStream?.read(&buffer, maxLength:1)
                    let dataa = Data(_: buffer)
                    for mybytes in dataa {
                        print(mybytes)
                        switch mybytes {
                        case Constants.FileMetaData:
                            print("in the else part")
                            self.fileIsComingFirstTime = true
                            let bufferMeta = [UInt8](repeating: 0, count: 1)
                            var getData : Data = Data(_: bufferMeta)
                            getData = self.GetAllResolvedMetaData(inputStream: fileInputStream!)
                            var msg : String = ""
                            for bytes in getData{
                                if bytes != 0{
                                    msg = msg + String(UnicodeScalar(UInt32(bytes))!)
                                }
                            }
                            fileMetaData = msg.components(separatedBy: ":-=")
                            metaDataRecives = true
                            self.counterDelegate = 0
                            self.recivingFileSize = 0
                            print(fileMetaData)
                            break
                        default:
                            print("default")
                        }
                    }
                    
                }
            }
            break
        default:
            print("default block")
        }
    }
    
    func GetAllResolvedMetaData( inputStream : InputStream)  -> Data{
        var bufferString = [UInt8](repeating: 0, count: 1)
        var dataString:Data = Data(_: bufferString)
        var condition = true
        while condition {
            inputStream.read(&bufferString, maxLength:1)
            let checkingdata = Data(_: bufferString)
            
            if checkingdata[0] == 59 {
                print("in the else \(checkingdata[0])")
                condition = false
                self.fileIsComming = true
                break
            }else{
                print(checkingdata[0])
                dataString = dataString + checkingdata
            }
        }
        return dataString
    }
    
}

// extentions for connection
// extention for msg socket connected check
extension ReciveFilesViewController : ConnectionProtocol{
    func connected() {
        
    }
    
    func connectionFailed() {
        showAlert(title: "Connection Interpreted", msg: "Connection is interpreted due to un expected reasons", handlerOK: {
            action in
            Comunicator.shared.inputstream?.close()
            Comunicator.shared.outputstream?.close()
            
            NEHotspotConfigurationManager.shared.removeConfiguration(forSSID: Constants.ssid!)
            self.performSegue(withIdentifier: "recivingFromAndroidToMain", sender: self)
        })
    }
    
    func disconnected() {
        
    }
    
    func failed(host: String, port: Int) {
        
    }
}
// extention for msg socket messages
extension ReciveFilesViewController : MsgFromAndroid {
    func sentIphoneStorageAgainToAndroid() {
        
        Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
    }
    
    func storageFromAndroid(data: Int64) {
        self.iosMsgConter += 1
        print("ios count \(self.iosMsgConter)")
        if self.iosMsgConter == 1{
            self.sizeOfCommingData = data
            
        }else if self.iosMsgConter == 2{
            if self.sizeOfCommingData == data{
                print("Android total storage in iphone reciving side")
                // sending file iphone storage to android
                self.sizeOfCommingData = data
                print("incomming \(sizeOfCommingData) phone used \(self.phoneFreeStorage) total \(totalStorage)")
                let Persentage :Float?
                if self.phoneFreeStorage > self.sizeOfCommingData {
                    print("totalStorage \(self.sizeOfCommingData) avalable space \(self.phoneFreeStorage)")
                    Persentage = Float((self.sizeOfCommingData + self.usedStorage!)) / Float( self.totalStorage!)
                    DispatchQueue.main.async {
                        self.progressnCommingDataSemiBar(persent: CGFloat(Persentage!))
                        
                    }
                    Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                    Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                }
                else {
                    Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                    Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                    print("no data is not able to transfering")
                }
            }else{
                Comunicator.shared.requestToAndroidToSentMsgAgain()
            }
        }else if self.iosMsgConter == 3{
            self.firstMsgFlops = true
            print("Android total storage in iphone reciving side")
            // sending file iphone storage to android
            self.sizeOfCommingData = data
            print("incomming \(sizeOfCommingData) phone used \(self.phoneFreeStorage) total \(totalStorage)")
            let Persentage :Float?
            if self.phoneFreeStorage > self.sizeOfCommingData {
                print("totalStorage \(self.sizeOfCommingData) avalable space \(self.phoneFreeStorage)")
                Persentage = Float((self.sizeOfCommingData + self.usedStorage!)) / Float( self.totalStorage!)
                DispatchQueue.main.async {
                    self.progressnCommingDataSemiBar(persent: CGFloat(Persentage!))
                    
                }
                Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
            }
            else {
                Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                print("no data is not able to transfering")
            }
        }
        
        // for secound time
        if firstMsgFlops{
            print("first time floap")
            if self.iosMsgConter == 3{
                self.sizeOfCommingData = data
                
            }else if self.iosMsgConter == 4{
                if self.sizeOfCommingData == data{
                    print("Android total storage in iphone reciving side")
                    // sending file iphone storage to android
                    self.sizeOfCommingData = data
                    print("incomming \(sizeOfCommingData) phone used \(self.phoneFreeStorage) total \(totalStorage)")
                    let Persentage :Float?
                    if self.phoneFreeStorage > self.sizeOfCommingData {
                        print("totalStorage \(self.sizeOfCommingData) avalable space \(self.phoneFreeStorage)")
                        Persentage = Float((self.sizeOfCommingData + self.usedStorage!)) / Float( self.totalStorage!)
                        DispatchQueue.main.async {
                            self.userProgressBar.setProgress(progress: CGFloat(Persentage!), animated: true)
                            
                        }
                        Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                        Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                    }
                    else {
                        Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                        Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                        print("no data is not able to transfering")
                    }
                }else{
                    Comunicator.shared.requestToAndroidToSentMsgAgain()
                }
            }else if self.iosMsgConter == 5{
                print("Android total storage in iphone reciving side")
                // sending file iphone storage to android
                self.sizeOfCommingData = data
                print("incomming \(sizeOfCommingData) phone used \(self.phoneFreeStorage) total \(totalStorage)")
                let Persentage :Float?
                if self.phoneFreeStorage > self.sizeOfCommingData {
                    print("totalStorage \(self.sizeOfCommingData) avalable space \(self.phoneFreeStorage)")
                    Persentage = Float((self.sizeOfCommingData + self.usedStorage!)) / Float( self.totalStorage!)
                    DispatchQueue.main.async {
                        self.userProgressBar.setProgress(progress: CGFloat(Persentage!), animated: true)
                        
                    }
                    Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                    Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                }
                else {
                    Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                    Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                    print("no data is not able to transfering")
                }
            }
            
        }else{
            if self.iosMsgConter == 4{
                self.sizeOfCommingData = data
                
            }else if self.iosMsgConter == 5{
                if self.sizeOfCommingData == data{
                    print("Android total storage in iphone reciving side")
                    // sending file iphone storage to android
                    self.sizeOfCommingData = data
                    print("incomming \(sizeOfCommingData) phone used \(self.phoneFreeStorage) total \(totalStorage)")
                    let Persentage :Float?
                    if self.phoneFreeStorage > self.sizeOfCommingData {
                        print("totalStorage \(self.sizeOfCommingData) avalable space \(self.phoneFreeStorage)")
                        Persentage = Float((self.sizeOfCommingData + self.usedStorage!)) / Float( self.totalStorage!)
                        DispatchQueue.main.async {
                            self.userProgressBar.setProgress(progress: CGFloat(Persentage!), animated: true)
                            
                        }
                        Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                        Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                    }
                    else {
                        Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                        Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                        print("no data is not able to transfering")
                    }
                }else{
                    Comunicator.shared.requestToAndroidToSentMsgAgain()
                }
            }else if self.iosMsgConter == 6{
                print("Android total storage in iphone reciving side")
                // sending file iphone storage to android
                self.sizeOfCommingData = data
                print("incomming \(sizeOfCommingData) phone used \(self.phoneFreeStorage) total \(totalStorage)")
                let Persentage :Float?
                if self.phoneFreeStorage > self.sizeOfCommingData {
                    print("totalStorage \(self.sizeOfCommingData) avalable space \(self.phoneFreeStorage)")
                    Persentage = Float((self.sizeOfCommingData + self.usedStorage!)) / Float( self.totalStorage!)
                    DispatchQueue.main.async {
                        self.userProgressBar.setProgress(progress: CGFloat(Persentage!), animated: true)
                        
                    }
                    Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                    Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                }
                else {
                    Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                    Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: phoneFreeStorage)
                    print("no data is not able to transfering")
                }
            }
        }
        
        
    }
    
    func SocketFromAndroidForFile(host: String, port: Int32) {
        DispatchQueue.main.async {
            self.fileCorrepted = true
            self.endOfFile = false
            print("in the case 10")
            self.currentConnectedIp = host
            self.portFile = port
            
            print(self.portFile)
            print(self.currentConnectedIp!)
            self.MakeFileSocketConnection()
        }
        
    }
    
    func transferCompleted() {
        DispatchQueue.main.async {
            self.performSegue(withIdentifier: "fileRecivingToDone", sender: self)
        }
    }
    
    func numberOfFiles(noFiles: Int32) {
        DispatchQueue.main.async {
            print("number of files\(noFiles)")
            if noFiles != 0 {
                self.FileInCommingProgress()
            }
        }
        
    }
    
    func fileFolder(folderName: String) {
        self.inComingFileType = folderName
    }
}

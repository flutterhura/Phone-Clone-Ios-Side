//
//  ReciveFilesViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 16/10/2021.
//

import UIKit



class ReciveFilesViewController: UIViewController {
    // these 2 variables are for the stream of socket
    var inputstreamSocket: InputStream?
    var outputstreamSocket: OutputStream?
    var host: String?
    var port: Int?
    var numberOfFilesRecived = 0
    var connectionRequest = 0
    var phoneFreeStorage: Int64 = 0
    var currentConnectedIp: String?
    var endOfFile = false
    var folderUrl : URL?
    //variables of lissning service
    let bonjourBrowser = NetServiceBrowser()
    var discoveredService: NetService?
    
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
            
            self.performSegue(withIdentifier: "recivingFromAndroidToMain", sender: self)
            
        },handlerNo: {_ in
            
        })
    }
    //make network in ios and android using stream
    // or with other device using sockets
    func MakeCommunicationWithAndroid(ip:String , portshost:Int)
    {
        let makingConection = BlockOperation()
        makingConection.addExecutionBlock {
            self.connectionRequest += 1
            self.host = ip     //this is IP number passing as string
            self.port = portshost               //this is port number
            Stream.getStreamsToHost(withName: self.host!, port: self.port!,inputStream: &self.inputstreamSocket, outputStream: &self.outputstreamSocket)
            //here we are going to calling a delegate function
            self.inputstreamSocket?.delegate = self as? StreamDelegate
            self.outputstreamSocket?.delegate = self as? StreamDelegate
            self.inputstreamSocket?.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
            self.outputstreamSocket?.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
            self.inputstreamSocket?.open()
            print("Here the input stream will open")
            self.outputstreamSocket?.open()
            print("connected")
            
        }
        makingConection.start()
    }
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
    func startDiscoveryingNsd() {
        let startingNsd = BlockOperation()
        startingNsd.addExecutionBlock {
            self.bonjourBrowser.delegate = self
            self.bonjourBrowser.searchForServices(ofType: "_http._tcp.", inDomain: "local")
            
        }
        self.bonjourBrowser.stop()
        startingNsd.start()
        
    }
    func FileInCommingProgress() {
        UIView.animateKeyframes(withDuration: 1, delay: 0.0, options: [], animations: {
            //            self.totalDataToTop.constant = 20
            //            self.barSpaceToTotalData.constant = 20
            self.totalData.transform = self.totalData.transform.translatedBy( x: 0.0, y: -25.0  )
            self.progressBarView.transform = self.totalData.transform.translatedBy( x: 0.0, y: -25.0  )
            self.recivingDataProgressUI.transform = self.totalData.transform.translatedBy( x: 0.0, y: -45.0  )
        }, completion: {_ in
            print("Completed")
            //
            
            self.recivingDataProgressUI.isHidden = false
        })
    }
    func sentMsgToAndroid(type:Int8,size:Int64)  {
        // int 2 is for the switch check in the
        
        let result = withUnsafePointer(to: type) {
            let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
            outputstreamSocket?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
            // INT 8 SENT ONLY ONE BYTE
        }
        print(result)
        var intSize = size
        let resultSize = withUnsafePointer(to: &intSize) {
            let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
            outputstreamSocket?.write(unsafePointer8, maxLength: MemoryLayout<Int64>.size)
            // INT 8 SENT ONLY ONE BYTE
        }
        print(resultSize)
    }
    
}

extension ReciveFilesViewController: NetServiceBrowserDelegate, NetServiceDelegate {
    
    func netServiceBrowser(_ browser: NetServiceBrowser, didFind service: NetService, moreComing: Bool) {
        discoveredService = service
        discoveredService?.delegate = self
        discoveredService?.resolve(withTimeout: 3)
    }
    func netServiceBrowser(_ browser: NetServiceBrowser, didNotSearch errorDict: [String : NSNumber]) {
        print(errorDict)
    }
    func netServiceBrowser(_ browser: NetServiceBrowser, didRemove service: NetService, moreComing: Bool) {
        print(service)
        //        self.discovered.removeAll { $0.name == service.name }
    }
    func netServiceDidResolveAddress(_ sender: NetService) {
        var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
        guard let data = sender.addresses?.first else { return }
        data.withUnsafeBytes { ptr in
            guard let sockaddr_ptr = ptr.baseAddress?.assumingMemoryBound(to: sockaddr.self) else {
                // handle error
                return
            }
            var sockaddr = sockaddr_ptr.pointee
            guard getnameinfo(sockaddr_ptr, socklen_t(sockaddr.sa_len), &hostname, socklen_t(hostname.count), nil, 0, NI_NUMERICHOST) == 0 else {
                return
            }
        }
        let ipAddress = String(cString:hostname)
        //this is ip address
        
        if sender.name == Constants.serviceName{
            currentConnectedIp = ipAddress
            print("ip \(ipAddress) port \(sender.port)")
            MakeCommunicationWithAndroid(ip: ipAddress, portshost: sender.port)
        }
        
        
    }
    
}
extension ReciveFilesViewController : StreamDelegate {
    
    func makeFolderTree(mainFolder : String) ->URL {
        var filePath = fileMetaData![3].components(separatedBy: "/")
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
            if(aStream == self.outputstreamSocket)
            {
                self.bonjourBrowser.stop()
                print("msg output:OutPutStream opened")
            }
            if aStream === self.fileOutputStream {
                self.bonjourBrowser.stop()
                print("file output:OutPutStream opened")
            }
            break
        case Stream.Event.errorOccurred:
            if(aStream === self.outputstreamSocket)
            {
                print("output:Error Occurred\n")
            }
            if aStream === self.inputstreamSocket{
                print("erroe input")
                showAlert(title: "Connection Interpreted", msg: "Connection is interpreted due to un expected reasons", handlerOK: {
                    action in
                    self.performSegue(withIdentifier: "recivingFromAndroidToMain", sender: self)
                })
            }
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
            if(aStream === self.outputstreamSocket)
            {
                print("msg output:endEncountered\n")
            }
            if aStream === self.fileOutputStream{
                
                print("file = endEncountered mean socket is closed\n")
            }
            if aStream === self.fileInputStream{
                numberOfFilesRecived+=1
                print("file = endEncountered mean socket input is closed\n")
                print("file = endEncountered mean socket input is closed\n")
                self.fileMetaData?.removeAll()
                self.metaDataRecives = false
                
                print("numberOfFilesRecived = \(numberOfFilesRecived)")
            }
            if aStream === self.inputstreamSocket{
                
            }
            break
            
        case Stream.Event.hasSpaceAvailable:
            if(aStream === self.outputstreamSocket)
            {
                print(" 1output:hasSpaceAvailable\n")
            }
            print("1Input = hasSpaceAvailable\n")
            break
            
        case Stream.Event.hasBytesAvailable:
            if(aStream === self.outputstreamSocket)
            {
                print("output:hasBytesAvailable\n")
            }
            if aStream === self.inputstreamSocket
            {
                print("Input:hasBytesAvailable\n")
                var buffer = [UInt8](repeating: 0, count: 1) //this breaks the bytes into groups of 4 bytes each
                if let length = self.inputstreamSocket?.read(&buffer, maxLength:1) {
                    if(length > 0){
                        let dataa = Data(_: buffer)
                        for mybytes in dataa {
                            print("case bytes \(mybytes)")
                            switch mybytes {
                            case Constants.complete:
                                self.performSegue(withIdentifier: "fileRecivingToDone", sender: self)
                                break
                            case Constants.numberOfFiles:
                                numberOfFiles = resolveInt()
                                print("number of files\(numberOfFiles)")
                                if numberOfFiles != 0 {
                                    self.FileInCommingProgress()
                                }
                                break
                            case Constants.fileTypeImage:
                                print("image")
                                self.inComingFileType = Constants.imageFolder
                                break
                            case Constants.fileTypeDocuments:
                                print("document")
                                self.inComingFileType = Constants.documentsFolder
                                break
                            case Constants.fileTypeVideo:
                                print("video")
                                self.inComingFileType = Constants.videoFolder
                                break
                            case Constants.fileTypeAudio:
                                print("audio")
                                self.inComingFileType = Constants.audioFolder
                                break
                            case Constants.androidTotalStorageType:
                                self.sizeOfCommingData = resolveLong()
                                print("incomming \(sizeOfCommingData) phone used \(usedStorage) total \(totalStorage)")
                                let Persentage :Float?
                                if self.phoneFreeStorage > self.sizeOfCommingData {
                                    print("totalStorage \(self.sizeOfCommingData) avalable space \(self.phoneFreeStorage)")
                                    Persentage = Float((self.sizeOfCommingData + self.usedStorage!)) / Float( self.totalStorage!)
                                    self.progressnCommingDataSemiBar(persent: CGFloat(Persentage!))
                                    self.sentMsgToAndroid(type: Constants.totalStorageOfIos, size: self.phoneFreeStorage)
                                }
                                else {
                                    self.sentMsgToAndroid(type: Constants.totalStorageOfIos, size: self.phoneFreeStorage)
                                    print("no data is not able to transfering")
                                }
                                break
                            case Constants.FilePathIsComming:
                                let bufferMeta = [UInt8](repeating: 0, count: 1)
                                var getData : Data = Data(_: bufferMeta)
                                getData = self.GetAllResolvedMetaData(inputStream: fileInputStream!)
                                
                                var msg : String = ""
                                for bytes in getData{
                                    if bytes != 0{
                                        msg = msg + String(UnicodeScalar(UInt32(bytes))!)
                                    }
                                }
                                let recivingPath = msg
                                let path =  fileMetaData![3]
                                print("path reciving = \(recivingPath) file path \(path)")
                                if recivingPath == path {
                                    print("Same File")
                                }else {
                                    print("not same File")
                                }
                                break
                            case Constants.FileIsComming:
                                self.fileCorrepted = true
                                self.endOfFile = false
                                print("in the case 10")
                                self.portFile = resolveInt()
                                print(portFile)
                                print(currentConnectedIp!)
                                MakeFileSocketConnection()
                                break
                            default:
                                print("default")
                            }
                        }
                        
                    }
                }
            }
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
                                self.writeToFile(data: dataa, fileName: self.fileMetaData![1],folderURL: self.folderUrl!)
                            }else{
                                
                                self.writeToFile(data: dataa, fileName: self.fileMetaData![1],folderURL: self.folderUrl!)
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
                                    let resources = try self.fileURL?.resourceValues(forKeys:[.fileSizeKey])
                                    let fileSize = resources?.fileSize!
                                    let incommingFile :Int = Int(self.fileMetaData![2])!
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
                            fileMetaData = msg.components(separatedBy: ":")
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
    
    func resolveInt() -> Int32 {
        var buffer = [UInt8](repeating: 0, count: 4) //this breaks the bytes into groups of
        self.inputstreamSocket?.read(&buffer, maxLength: 4)
        var dataa = Data(bytes: buffer)
        dataa.reverse()
        let number = dataa.withUnsafeBytes( {(pointer: UnsafeRawBufferPointer) -> Int32 in
            return pointer.load(as: Int32.self)
        })
        print("integer \(number)")
        return number
        
    }
    func resolveLong() -> Int64 {
        
        var buffer = [UInt8](repeating: 0, count: 8) //this breaks the bytes into groups of
        self.inputstreamSocket?.read(&buffer, maxLength: 8)
        var dataa = Data(bytes: buffer)
        dataa.reverse()
        let number = dataa.withUnsafeBytes( {(pointer: UnsafeRawBufferPointer) -> Int64 in
            return pointer.load(as: Int64.self)
        })
        print("long \(number)")
        //        return number
        return number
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


extension UIDevice {
    func MBFormatter(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = ByteCountFormatter.Units.useMB
        formatter.countStyle = ByteCountFormatter.CountStyle.decimal
        formatter.includesUnit = false
        return formatter.string(fromByteCount: bytes) as String
    }
    
    //MARK: Get String Value
    var totalDiskSpaceInGB:String {
        return ByteCountFormatter.string(fromByteCount: totalDiskSpaceInBytes, countStyle: ByteCountFormatter.CountStyle.decimal)
    }
    
    var freeDiskSpaceInGB:String {
        return ByteCountFormatter.string(fromByteCount: freeDiskSpaceInBytes, countStyle: ByteCountFormatter.CountStyle.decimal)
    }
    
    var usedDiskSpaceInGB:String {
        return ByteCountFormatter.string(fromByteCount: usedDiskSpaceInBytes, countStyle: ByteCountFormatter.CountStyle.decimal)
    }
    
    var totalDiskSpaceInMB:String {
        return MBFormatter(totalDiskSpaceInBytes)
    }
    
    var freeDiskSpaceInMB:String {
        return MBFormatter(freeDiskSpaceInBytes)
    }
    
    var usedDiskSpaceInMB:String {
        return MBFormatter(usedDiskSpaceInBytes)
    }
    
    //MARK: Get raw value
    var totalDiskSpaceInBytes:Int64 {
        guard let systemAttributes = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory() as String),
              let space = (systemAttributes[FileAttributeKey.systemSize] as? NSNumber)?.int64Value else { return 0 }
        return space
    }
    
    /*
     Total available capacity in bytes for "Important" resources, including space expected to be cleared by purging non-essential and cached resources. "Important" means something that the user or application clearly expects to be present on the local system, but is ultimately replaceable. This would include items that the user has explicitly requested via the UI, and resources that an application requires in order to provide functionality.
     Examples: A video that the user has explicitly requested to watch but has not yet finished watching or an audio file that the user has requested to download.
     This value should not be used in determining if there is room for an irreplaceable resource. In the case of irreplaceable resources, always attempt to save the resource regardless of available capacity and handle failure as gracefully as possible.
     */
    var freeDiskSpaceInBytes:Int64 {
        if #available(iOS 11.0, *) {
            if let space = try? URL(fileURLWithPath: NSHomeDirectory() as String).resourceValues(forKeys: [URLResourceKey.volumeAvailableCapacityForImportantUsageKey]).volumeAvailableCapacityForImportantUsage {
                return space ?? 0
            } else {
                return 0
            }
        } else {
            if let systemAttributes = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory() as String),
               let freeSpace = (systemAttributes[FileAttributeKey.systemFreeSize] as? NSNumber)?.int64Value {
                return freeSpace
            } else {
                return 0
            }
        }
    }
    
    var usedDiskSpaceInBytes:Int64 {
        return totalDiskSpaceInBytes - freeDiskSpaceInBytes
    }
    
}


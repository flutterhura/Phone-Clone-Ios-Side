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
    var phoneUsedStorage: Int64 = 0
    var currentConnectedIp: String?
    var endOfFile = false
    
    //variables of lissning service
    let bonjourBrowser = NetServiceBrowser()
    var discoveredService: NetService?
    
    var msgFromUser = ""
    //this variable is for checking the file is comming or not
    var fileIsComming : Bool = false
    var metaDataRecives : Bool = false
    var tellAndroidReadyness : Bool = false
    var fileMetaData: [String]?
    var counterDelegate = 0
    var fileURL : URL?
    var fileInputStream :InputStream?
    var fileOutputStream :OutputStream?
    var inComingImageType :String?
    var sizeOfCommingData:Int64 = 0
    
    @IBOutlet weak var totalData: UILabel!
    var fileCorrepted = true
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.startDiscoveryingNsd()
        phoneUsedStorage = UIDevice.current.freeDiskSpaceInBytes
        // Do any additional setup after loading the view.
    }
    
    func convertToDictionary(text: String) -> [String:AnyObject]? {
        if let data = text.data(using: .utf8) {
            do {
                let json = try JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String:AnyObject]
                return json
            } catch {
                print(String(describing: error))
                
            }
        }
        return nil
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
    
    
    func startDiscoveryingNsd() {
        let startingNsd = BlockOperation()
        startingNsd.addExecutionBlock {
            self.bonjourBrowser.delegate = self
            self.bonjourBrowser.searchForServices(ofType: "_http._tcp.", inDomain: "local")
            
        }
        self.bonjourBrowser.stop()
        startingNsd.start()
        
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
    //    var count = 0
    func writeToFile(data: Data, fileName: String,folderName:String){
        
        // here we are geting the folder name and its path to save further in the folder
        
        let fileManager = FileManager.default
        let documentsFolder = try! fileManager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
        let folderURL = documentsFolder.appendingPathComponent(folderName)
        let folderExists = (try? folderURL.checkResourceIsReachable()) ?? false
        do {
            //
            if !folderExists {
                try fileManager.createDirectory(at: folderURL, withIntermediateDirectories: false)
            }
            fileURL = folderURL.appendingPathComponent(fileName)
            if FileManager.default.fileExists(atPath: fileURL!.path) {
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
            else {
                // if file does not exist write data for the first time
                do{
                    try data.write(to: fileURL!, options: .atomic)
                    print("first time")
                }catch {
                    print("Unable to write in new file.")
                }
            }
            
        } catch { print(error) }
        // get path of directory
        //        guard let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).last else {
        //            return
        //        }
        // create file url
        //        let fileurl =  dataPath.appendingPathComponent(fileName)
        // if file exists then write data
        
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
                sleep(2)
                if self.connectionRequest < 6{
                    print("ip \(self.host!) port \(self.port!)")
                    print("connection request \(self.connectionRequest)")
                    self.MakeCommunicationWithAndroid(ip: self.host!, portshost: self.port!)
                }
            }
            if aStream === self.fileOutputStream {
                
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
                totalData.text = "reviced files \(numberOfFilesRecived)"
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
                            print(mybytes)
                            switch mybytes {
                            case Constants.fileRecivingTypeImage:
                                print("image")
                                self.inComingImageType = Constants.imageFolder
                                break
                            case Constants.fileRecivingTypeDocuments:
                                print("document")
                                self.inComingImageType = Constants.documentsFolder
                                break
                            case Constants.fileRecivingTypeVideo:
                                print("video")
                                self.inComingImageType = Constants.videoFolder
                                break
                            case Constants.fileRecivingTypeAudio:
                                print("audio")
                                self.inComingImageType = Constants.audioFolder
                                break
                            case Constants.androidTotalStorageType:
                                self.sizeOfCommingData = resolveLong()
                                
                                if self.phoneUsedStorage > self.sizeOfCommingData {
                                    
                                    print("totalStorage \(self.sizeOfCommingData) avalable space \(self.phoneUsedStorage)")
                                    
                                    self.sentMsgToAndroid(type: Constants.totalStorageOfIos, size: self.phoneUsedStorage)
                                }
                                else {
                                    self.sentMsgToAndroid(type: Constants.totalStorageOfIos, size: self.phoneUsedStorage)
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
                                let port = resolveInt()
                                print(port)
                                print(currentConnectedIp!)
                                Stream.getStreamsToHost(withName: currentConnectedIp!, port: Int(port), inputStream: &fileInputStream, outputStream: &fileOutputStream)
                                fileOutputStream!.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
                                fileOutputStream!.open()
                                fileInputStream!.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
                                fileInputStream!.open()
                                fileInputStream?.delegate = self as? StreamDelegate
                                fileOutputStream?.delegate = self as? StreamDelegate
                                
                                break
                                
                            case 11:
                                var outerLoopString:Bool = true
                                var asciCodeList:Array<Int32> = [Int32]()
                                var check:Int32
                                while outerLoopString {
                                    var bufferString = [UInt8](repeating: 0, count: 2)
                                    if let lengthString = self.inputstreamSocket?.read(&bufferString, maxLength:2){
                                        if lengthString > 0 {
                                            
                                            let dataString = Data(bytes: bufferString)
                                            for bytesString in dataString {
                                                check = Int32(bytesString)
                                                print("\(bytesString) string bytes")
                                                if(check == 48){
                                                    outerLoopString = false
                                                    print("here")
                                                    break
                                                }else if check != 0 {
                                                    asciCodeList.append(check)
                                                }
                                            }
                                            var msgFromUser = ""
                                            if(!outerLoopString){
                                                print(asciCodeList.count)
                                                for asci in asciCodeList {
                                                    let s = String(UnicodeScalar(UInt32(asci))!)
                                                    print("\(s) main asci")
                                                    msgFromUser = msgFromUser+s
                                                    print("\(msgFromUser) main thing")
                                                    //                                                    self.RecivedMsg.text = msgFromUser
                                                }
                                                print("sum of number")
                                                break;
                                            }                                            }
                                    }
                                }
                                print("case1")
                                break
                            case 2:
                                let intergerData = resolveInt()
                                print(intergerData)
                                break
                            case 3:
                                
                                print("case1")
                                break
                            case 40:
                                print("in the case 40 msg from android \(self.counterDelegate)")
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
                let countOfBytes = 1024
                if metaDataRecives {
                    while self.fileInputStream!.hasBytesAvailable {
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
                                self.counterDelegate += 1
                                print("\(self.counterDelegate) bytes name \(self.inComingImageType)")
                                var dataa:Data
                                if(lengthOfFile < countOfBytes){
                                    dataa = Data(bytes: buffer.dropLast(countOfBytes-lengthOfFile))
                                    self.writeToFile(data: dataa, fileName: self.fileMetaData![1],folderName : self.inComingImageType!)
                                    print("count \(dataa.count)")
                                }else{
                                    dataa = Data(bytes: buffer)
                                    self.writeToFile(data: dataa, fileName: self.fileMetaData![1],folderName : self.inComingImageType!)
                                }
                                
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
                                    let resources = try self.fileURL?.resourceValues(forKeys:[.fileSizeKey])
                                    let fileSize = resources?.fileSize!
                                    
                                    if !self.fileMetaData!.isEmpty {
                                        
                                        let incommingFile :Int = Int(self.fileMetaData![2])!
                                        print("incoming \(incommingFile) file \(fileSize) ")
                                        if  incommingFile == fileSize {
                                            self.fileCorrepted = false
                                            runTask.cancelAllOperations()
                                            print("File Recived")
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
                    }
                    
                    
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
        return number
    }
    
    func GetAllResolvedCharectors()  -> String{
        var outerLoopString:Bool = true
        var asciCodeList:Array<Int32> = [Int32]()
        var check:Int32
        while outerLoopString {
            var bufferString = [UInt8](repeating: 0, count: 2)
            if let lengthString = self.inputstreamSocket?.read(&bufferString, maxLength:2){
                if lengthString > 0 {
                    let dataString = Data(bytes: bufferString)
                    for bytesString in dataString {
                        check = Int32(bytesString)
                        print("\(bytesString) string bytes")
                        // 48 is terminting number sent zero in java side
                        if check != 0 {
                            asciCodeList.append(check)
                        }else {
                            outerLoopString = false
                            print("here")
                            break
                        }
                    }
                    var msgFromUser = ""
                    if(!outerLoopString){
                        print(asciCodeList.count)
                        for asci in asciCodeList {
                            let s = String(UnicodeScalar(UInt32(asci))!)
                            print("\(s) main asci")
                            msgFromUser = msgFromUser + s
                        }
                        return msgFromUser
                        break;
                    }
                    
                }else {print("working break")
                    break
                }
            }else{print("terminating")}
        }
        return "''"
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
    
    
    func FileStream()  {
        var loop = true
        while loop {
            if metaDataRecives {
                sleep(2)
                while self.fileInputStream!.hasBytesAvailable {
                    var lengthOfFile = 0
                    var buffer = [UInt8](repeating: 0, count: 2048) //this breaks the bytes into groups of 4 bytes each
                    let getBytes = BlockOperation()
                    getBytes.qualityOfService = .utility
                    getBytes.addExecutionBlock {
                        print("in the get part")
                        lengthOfFile = (self.fileInputStream?.read(&buffer, maxLength:2048))!
                    }
                    let writeFile = BlockOperation()
                    writeFile.qualityOfService = .utility
                    writeFile.addExecutionBlock {
                        print("in the write")
                        if(lengthOfFile > 0){
                            self.counterDelegate += 1
                            print("\(self.counterDelegate) bytes")
                            let dataa = Data(bytes: buffer)
                            self.writeToFile(data: dataa, fileName: self.fileMetaData![1],folderName: "Images")
                        }
                        
                    }
                    let runTask = OperationQueue()
                    runTask.maxConcurrentOperationCount = 1
                    runTask.addOperations([getBytes,writeFile], waitUntilFinished: true)
                }
                self.fileMetaData?.removeAll()
                print("loop terminating \(self.fileMetaData)")
                
                self.metaDataRecives = false
                loop = false
                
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
                        print(fileMetaData)
                        break
                    default:
                        print("default")
                    }
                }
                
            }
            
        }
        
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

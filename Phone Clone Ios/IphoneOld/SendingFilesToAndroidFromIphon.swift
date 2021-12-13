//
//  SendingFilesToAndroid.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 05/11/2021.
//

import UIKit
import Photos
import NetworkExtension
import GoogleMobileAds

class SendingFilesToAndroidFromIphon: UIViewController{
    // these are for the ui view
    
    @IBOutlet weak var totalDataUIView: UIView!
    @IBOutlet weak var documentUiView: UIView!
    @IBOutlet weak var videoUiView: UIView!
    @IBOutlet weak var imageUiView: UIView!
    @IBOutlet weak var toolbarHeading: UILabel!
    
    // viewControllerFor banner
    @IBOutlet weak var bannerViewController: UIView!
    var DocumnetUrl : Array<URL>?
    
    var totalDataInBytes :Int64 = 0
    var imagesDataInBytes :Int64 = 0
    var videoDataInBytes :Int64 = 0
    var documentsDataInBytes :Int64 = 0
    
    var ImageListAssest : PHFetchResult<PHAsset>?
    var VideoListAssest : PHFetchResult<PHAsset>?
    
    
    var blockOperations = BlockOperation()
    //........
    // total data in android
    @IBOutlet weak var textImagesMbs: UILabel!
    @IBOutlet weak var textTotalMbs: UILabel!
    @IBOutlet weak var textDocumentsMbs: UILabel!
    @IBOutlet weak var textVideosMbs: UILabel!
    // sended data text to android
    @IBOutlet weak var sendedTotalDataText: UILabel!
    @IBOutlet weak var sendedImagesDataText: UILabel!
    @IBOutlet weak var sendedVideoDataText: UILabel!
    @IBOutlet weak var sendedDocumentDataText: UILabel!
    //........
    
    var fileInputstream: InputStream?
    var fileOutputstream: OutputStream?
    //image sending funtion varialbles
    var sendingImagesFirst = true ,videosSendingFirst = true ,documentSendingFirst = true
    var sendingType = 1 , sendingImages = 1 ,sendingVideo = 2 , sendingDocument = 3
    var numberOfSendedImage = 0 , numberOfSendedVideo = 0 , numberOfSendedDocument = 0
    // variables for sockets
    var host: String?
    var port: Int?
    var curentFileSendingBytes = 0
    var sendedFileSize: Int64 = 0, sendedImagesSize: Int32 = 0,fileSizeForUpdater: Int32 = 0, sendedVideosSize: Int32 = 0 ,sendedDocumentsSize: Int32 = 0
    var currentFileSendingSize: Int64 = 0
    
    // persentage uiviews
    @IBOutlet weak var totalPersentageText: UILabel!
    
    @IBOutlet weak var imagePersentageText: UILabel!
    @IBOutlet weak var textDocumentPersentage: UILabel!
    @IBOutlet weak var videosPersentageText: UILabel!
    // progress bar
    @IBOutlet weak var totalProgressBar: UIProgressView!
    
    @IBOutlet weak var imageProgressBar: UIProgressView!
    
    @IBOutlet weak var videosProgressBar: UIProgressView!
    
    @IBOutlet weak var documentProgressBar: UIProgressView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        UIApplication.shared.isIdleTimerDisabled = true
        self.setFontSizeMultiScreen()
        self.setTextToMbs()
        Comunicator.shared.connectionDelegate = self
        Comunicator.shared.MsgDelegate = self
        AdsClassForAll.shared.loadBannerAdd()
        addBannerViewToView(AdsClassForAll.shared.bannerView)
        self.sendAllFilesToAndroid()
        
    }
    func addBannerViewToView(_ bannerView: GADBannerView) {
        AdsClassForAll.shared.bannerView.rootViewController = self
        self.bannerViewController.addSubview(AdsClassForAll.shared.bannerView)
    }
    func setTextToMbs(){
        self.textTotalMbs.text = Utils.converByteToHumanReadable(bytes: self.totalDataInBytes)
        
        self.textImagesMbs.text = Utils.converByteToHumanReadable(bytes: Int64(self.imagesDataInBytes))
        
        self.textVideosMbs.text = Utils.converByteToHumanReadable(bytes: Int64(self.videoDataInBytes))
        self.textDocumentsMbs.text = Utils.converByteToHumanReadable(bytes: Int64(self.documentsDataInBytes))
    }
    
    @IBAction func goBackButton(_ sender: UIButton) {
        showAlert(title: "Warning", msg: "Are you sure to turn off", handlerOK: {
            action in
            Comunicator.shared.fileOutputstream?.close()
            Comunicator.shared.fileInputstream?.close()
            Comunicator.shared.inputstream?.close()
            Comunicator.shared.outputstream?.close()
            
            NEHotspotConfigurationManager.shared.removeConfiguration(forSSID: Constants.ssid!)
            self.performSegue(withIdentifier: "sendingFilesToAndroidToMain", sender: self)
        },handlerNo: {_ in
            
        })
    }
    
    func readyForFile(){
        print("ready sending")
        Comunicator.shared.readyToReciveFile(type: Constants.readyToReciveAFile)
    }
    func showToast(message : String, font: UIFont) {
        
        let toastLabel = UILabel(frame: CGRect(x: self.view.frame.size.width/2 - 75, y: self.view.frame.size.height-100, width: 150, height: 35))
        toastLabel.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        toastLabel.textColor = UIColor.white
        toastLabel.font = font
        toastLabel.textAlignment = .center;
        toastLabel.text = message
        toastLabel.alpha = 1.0
        toastLabel.layer.cornerRadius = 10;
        toastLabel.clipsToBounds  =  true
        self.view.addSubview(toastLabel)
        UIView.animate(withDuration: 4.0, delay: 0.1, options: .curveEaseOut, animations: {
            toastLabel.alpha = 0.0
        }, completion: {(isCompleted) in
            toastLabel.removeFromSuperview()
        })
    }
    
    func initFileSendingConnection(filePort : Int){
        //this is port number
        Stream.getStreamsToHost(withName: self.host!, port: filePort,inputStream: &self.fileInputstream, outputStream: &self.fileOutputstream)
        //here we are going to calling a delegate function
        self.fileInputstream?.delegate = self
        self.fileOutputstream?.delegate = self
        self.fileInputstream?.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
        self.fileOutputstream?.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
        self.fileInputstream?.open()
        
        print("Here the file input stream will open")
        self.fileOutputstream?.open()
        blockOperations.start()
        print("file connected")
        print("current thread \(Thread.current)")
        
    }
}
// this extention is for ui views settings
extension SendingFilesToAndroidFromIphon {
    func setFontSizeMultiScreen() {
        // iphone 5s,SE screen width 320
        if (self.view.frame.width == 320) {
            makeCurveOfViews(cornerRadius: 12,borderWidth: 4)
            
            
        }
        // iphone 6,6s,7,etc width 375 390 iphone 12
        else if (self.view.frame.width == 375 || self.view.frame.width == 390) {
            makeCurveOfViews(cornerRadius: 12,borderWidth: 4)
            toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 20)
            
            
        }
        // iphone 7 plus, 8 plus, xs max,etc width 414
        else if (self.view.frame.width == 414 || self.view.frame.width == 428 || self.view.frame.width == 476) {
            makeCurveOfViews(cornerRadius: 12,borderWidth: 4)
            toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 22)
            
        }
        // ipad pro 12.9
        else if (self.view.frame.width == 1024) {
            makeCurveOfViews(cornerRadius: 28,borderWidth: 10)
            
        }
        // ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                 self.view.frame.width == 810) {
            makeCurveOfViews(cornerRadius: 28,borderWidth: 10)
            
        }
        // ipad pro 9.7 , ipad air 2, ipad mini 4
        else if (self.view.frame.width == 768) {
            makeCurveOfViews(cornerRadius: 14,borderWidth: 8)
            
        }
    }
    func makeCurveOfViews(cornerRadius:Float,borderWidth:Float){
        
        imageUiView.layer.cornerRadius = CGFloat(cornerRadius)
        imageUiView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        imageUiView.layer.borderWidth = CGFloat(borderWidth)
        
        videoUiView.layer.cornerRadius = CGFloat(cornerRadius)
        videoUiView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        videoUiView.layer.borderWidth = CGFloat(borderWidth)
        
        documentUiView.layer.cornerRadius = CGFloat(cornerRadius)
        documentUiView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        documentUiView.layer.borderWidth = CGFloat(borderWidth)
        totalDataUIView.layer.cornerRadius = CGFloat(cornerRadius)
        totalDataUIView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        totalDataUIView.layer.borderWidth = CGFloat(borderWidth)
        
        
    }
    func hexStringToUIColor (hex:String) -> UIColor {
        var cString:String = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        if (cString.hasPrefix("#")) {
            cString.remove(at: cString.startIndex)
        }
        
        if ((cString.count) != 6) {
            return UIColor.gray
        }
        
        var rgbValue:UInt64 = 0
        Scanner(string: cString).scanHexInt64(&rgbValue)
        
        return UIColor(
            red: CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgbValue & 0x0000FF) / 255.0,
            alpha: CGFloat(1.0)
        )
    }
}
// this extentions is for the file sending updater
extension SendingFilesToAndroidFromIphon {
    func onFileSendingStart(metaData: String) {
        print("file sending start \(metaData)")
    }
    
    func onFileProgressUpdate(size: Int64) {
        
        print("sending type \(sendingType)")
        switch(sendingType){
        case sendingImages:
            sendedImagesSize = sendedImagesSize + Int32(size)
            
            print("image size \(sendedImagesSize) ")
            
            numberOfSendedImage += 1
            print("in the image case \(numberOfSendedImage) sended file size \(self.sendedFileSize)")
            self.sendedFileSize = self.sendedFileSize + size
            print("sended file \(self.sendedFileSize) size of sended file \(size)")
            DispatchQueue.main.async {
                self.updateImageProgressBar()
                self.updateTotalProgressBar()
            }
            DispatchQueue.global(qos: .userInteractive).asyncAfter(deadline: .now() + 1) {
                self.sendAllFilesToAndroid()
            }
            DispatchQueue.main.async {
                if self.totalDataInBytes == self.sendedFileSize{
                    self.performSegue(withIdentifier: "SendingFileToDoneScreen", sender: self)
                }
            }
            
            
            break
        case sendingVideo:
            sendedVideosSize = sendedVideosSize + Int32(size)
            numberOfSendedVideo += 1
            print("in the video case \(numberOfSendedVideo) sended video sizes \(sendedVideosSize)")
            self.sendedFileSize = self.sendedFileSize + size
            DispatchQueue.main.async {
                self.updateVideoProgressBar()
                self.updateTotalProgressBar()
            }
            
            DispatchQueue.global(qos: .userInteractive).asyncAfter(deadline: .now() + 1) {
                self.sendAllFilesToAndroid()
            }
            DispatchQueue.main.async {
                if self.totalDataInBytes == self.sendedFileSize{
                    self.performSegue(withIdentifier: "SendingFileToDoneScreen", sender: self)
                }
            }
            
            break
        case sendingDocument:
            self.sendedDocumentsSize = self.sendedDocumentsSize + Int32(size)
            self.sendedFileSize = self.sendedFileSize + size
            numberOfSendedDocument += 1
            print("in the document case \(numberOfSendedDocument)")
            DispatchQueue.main.async {
                self.updateDocumentProgressBar()
                self.updateTotalProgressBar()
                self.sendAllFilesToAndroid()
            }
            
            DispatchQueue.main.async {
                if self.totalDataInBytes == self.sendedFileSize{
                    self.performSegue(withIdentifier: "SendingFileToDoneScreen", sender: self)
                }
            }
            
            break
        default:
            print("all files are sended")
            
            break
        }
    }
    func onFileProgressUpdate50(size: Int64){
        self.fileSizeForUpdater = self.fileSizeForUpdater + Int32(size)
        print("sending type \(sendingType)")
        switch(sendingType){
        case sendingImages:
            sendedImagesSize = sendedImagesSize + Int32(size)
            self.sendedFileSize = self.sendedFileSize + size
            DispatchQueue.main.async {
                self.updateImageProgressBar()
                self.updateTotalProgressBar()
            }
            break
        case sendingVideo:
            sendedVideosSize = sendedVideosSize + Int32(size)
            self.sendedFileSize = self.sendedFileSize + size
            DispatchQueue.main.async {
                self.updateVideoProgressBar()
                self.updateTotalProgressBar()
            }
            break
        case sendingDocument:
            self.sendedDocumentsSize = self.sendedDocumentsSize + Int32(size)
            self.sendedFileSize = self.sendedFileSize + size
            DispatchQueue.main.async {
                self.updateDocumentProgressBar()
                self.updateTotalProgressBar()
            }
            break
        default:
            print("all files are sended")
            
            break
        }
    }
    
    func onFileSendingFailed(metaData: String, error: String) {
        
    }
    
    func onFileSendedComplete(metaData: String) {
        
    }
    func updateImageProgressBar(){
        print("sended \(self.sendedImagesSize) totalImage \(self.imagesDataInBytes)")
        let persentageI = Float(self.sendedImagesSize) / Float(self.imagesDataInBytes)
        
        print("sent \(self.sendedImagesSize) totalImage \(self.imagesDataInBytes) persentage \(persentageI) here the text \( String(format: "%.1f", persentageI)) %")
        //self.showToast(message: "hello in the thread", font: .systemFont(ofSize: 12.0))
        self.imageProgressBar.progress = persentageI
        self.sendedImagesDataText.text = Utils.converByteToHumanReadable(bytes: Int64(self.sendedImagesSize))
        self.imagePersentageText.text = "\( String(format: "%.1f", persentageI * 100)) %"
        
    }
    func updateVideoProgressBar(){
        let persentageV = Float(self.sendedVideosSize) / Float(self.videoDataInBytes)
        
        print("sended \(self.sendedVideosSize) totalVideos \(self.videoDataInBytes) persentage \(persentageV)")
        self.videosPersentageText.text = "\( String(format: "%.1f", persentageV * 100)) %"
        self.sendedVideoDataText.text = Utils.converByteToHumanReadable(bytes: Int64(self.sendedVideosSize))
        self.videosProgressBar.setProgress(persentageV, animated: true)
    }
    func updateDocumentProgressBar(){
        let persentageD = Float(self.sendedDocumentsSize) / Float(self.documentsDataInBytes)
        print("sended \(self.sendedDocumentsSize) totalDocuments \(self.documentsDataInBytes) persentage \(persentageD)")
        
        self.sendedDocumentDataText.text = Utils.converByteToHumanReadable(bytes: Int64(self.sendedDocumentsSize))
        self.textDocumentPersentage.text = "\( String(format: "%.1f", persentageD)) %"
        self.documentProgressBar.setProgress(persentageD, animated: true)
    }
    func updateTotalProgressBar(){
        let persentageT = Float(self.sendedFileSize) / Float(self.totalDataInBytes)
        print("sended \(self.sendedFileSize) total \(self.totalDataInBytes) persentage \(persentageT)")
        self.sendedTotalDataText.text = Utils.converByteToHumanReadable(bytes: Int64(self.sendedFileSize))
        
        self.totalPersentageText.text = "\( String(format: "%.1f", persentageT*100)) %"
        self.totalProgressBar.setProgress(persentageT, animated: true)
        //   self.totalProgressBar.setProgress(persentageT, animated: true)
        
        
        
        
    }
}
// extention for msg socket connected check
extension SendingFilesToAndroidFromIphon : ConnectionProtocol{
    func connected() {
        print("connected msg")
    }
    func connectionFailed() {
        print("connection failed")
        DispatchQueue.main.async {
            self.showAlert(title: "Connection Interpreted", msg: "Connection is interpreted due to un expected reasons", handlerOK: {
                action in
                Comunicator.shared.inputstream?.close()
                Comunicator.shared.outputstream?.close()
                
                NEHotspotConfigurationManager.shared.removeConfiguration(forSSID: Constants.ssid!)
                self.performSegue(withIdentifier: "sendingFilesToAndroidToMain", sender: self)
            })
            
        }
    }
    func disconnected() {
        
        print("disconnected msg")
    }
    
    func failed(host: String, port: Int) {
        
        DispatchQueue.main.async {
            self.performSegue(withIdentifier: "sendingFilesToAndroidToMain", sender: self)
        }
    }
}
// extention for msg socket messages
extension SendingFilesToAndroidFromIphon : MsgFromAndroid {
    func sentIphoneStorageAgainToAndroid() {
        
    }
    
    func SocketFromAndroidForFile(host: String, port: Int32) {
        self.host = host
        self.port = Int(port)
        DispatchQueue.main.async {
            self.initFileSendingConnection(filePort: Int(port))
        }
    }
    
    func transferCompleted() {
        
    }
    
    func numberOfFiles(noFiles: Int32) {
        
    }
    
    func fileFolder(folderName: String) {
        
    }
    
    func storageFromAndroid(data: Int64) {
        
    }
}
// file delegate extention
extension SendingFilesToAndroidFromIphon : StreamDelegate{
    func stream(_ aStream: Stream, handle eventCode: Stream.Event)
    {
        switch eventCode {
            // this enevt code is for the connection
        case Stream.Event.openCompleted :
            if aStream === self.fileOutputstream{
                //                    print("output stream is opened mean connected")
                switch(self.sendingType){
                case self.sendingImages:
                    print("sending the image")
                    self.ImageListAssest![self.numberOfSendedImage].requestContentEditingInput(with: PHContentEditingInputRequestOptions()) { (input, _) in
                        let url = input?.fullSizeImageURL
                        print("image url \(url)")
                        self.sentFileToAndroid(fileUrl: url!)
                    }
                    break
                case self.sendingVideo:
                    let assesChech = self.VideoListAssest![self.numberOfSendedVideo].requestContentEditingInput(with: PHContentEditingInputRequestOptions(), completionHandler: { (contentEditingInput, dictInfo) in
                        let strURL = (contentEditingInput!.audiovisualAsset as? AVURLAsset)?.url.absoluteString
                        
                        let url = URL(string: strURL!)
                        self.sentFileToAndroid(fileUrl: url!)
                    })
                    
                    
                    break
                case self.sendingDocument:
                    self.sentFileToAndroid(fileUrl: self.DocumnetUrl![self.numberOfSendedDocument])
                    break
                default:
                    print("in the default method")
                }
                
            }
            //                print("input stream is opened mean connected")
            break
        case Stream.Event.errorOccurred:
            if aStream === self.fileOutputstream{
                //                    print("error ocure mean connection is not establised")
                
                self.readyForFile()
            }
            //                print("error ocure mean connection is not establised input")
            break
        case Stream.Event.endEncountered:
            if aStream === self.fileInputstream{
                //                    print("end encounted mean socket is closed")
                
                self.fileInputstream?.remove(from: RunLoop.current, forMode: RunLoop.Mode.default)
                self.fileOutputstream?.remove(from: RunLoop.current, forMode: RunLoop.Mode.default)
                print("check details \(self.currentFileSendingSize)")
                DispatchQueue.global().async {
                    self.fileSizeForUpdater = self.fileSizeForUpdater + Int32(self.curentFileSendingBytes)
                    print("fileSize for update \(self.fileSizeForUpdater )")
                    var actualFileSize = self.currentFileSendingSize - Int64(self.fileSizeForUpdater)
                    actualFileSize = actualFileSize + Int64(self.curentFileSendingBytes)
                    print("file size update \(actualFileSize)")
                    self.onFileProgressUpdate(size: Int64(actualFileSize))
                    self.curentFileSendingBytes = 0
                }
                
            }
            //                print("end encounted mean socket is closed")
            break
        case Stream.Event.hasSpaceAvailable:
            if aStream === self.fileOutputstream{
                //                    print("output stream has space")
            }
            //                print("input stream has space")
            break
        case Stream.Event.hasBytesAvailable:
            if aStream === self.fileOutputstream{
                //                    print("out put stream have bytes")
            }
            if aStream === self.fileInputstream {
                //                    print("file input stream have bytes mean that data is comming ")
                var buffer = [UInt8](repeating: 0, count: 1) //this breaks the bytes into groups of
                self.fileInputstream?.read(&buffer, maxLength: 1)
                let dataa = Data(_: buffer)
                for data in dataa {
                    print("input coming  data \(data)")
                }
                
            }
            break
        default:
            print("some other case")
        }
    }
}
// this extention is for the sending file
extension SendingFilesToAndroidFromIphon {
    
    func sentFileToAndroid(fileUrl : URL){
        OperationQueue().addOperation {
            
            switch (self.sendingType){
            case self.sendingImages:
                let resources = PHAssetResource.assetResources(for: self.ImageListAssest![self.numberOfSendedImage]) // your PHAssetNo
                
                if let resource = resources.first {
                    let unsignedInt64 = resource.value(forKey: "fileSize") as? CLong
                    let sizeOnDisk = Int64(bitPattern: UInt64(unsignedInt64!))
                    self.currentFileSendingSize = sizeOnDisk
                    
                }
                break
            case self.sendingVideo:
                let resources = PHAssetResource.assetResources(for: self.VideoListAssest![self.numberOfSendedVideo]) // your PHAssetNo
                if let resource = resources.first {
                    let unsignedInt64 = resource.value(forKey: "fileSize") as? CLong
                    let sizeOnDisk = Int64(bitPattern: UInt64(unsignedInt64!))
                    self.currentFileSendingSize = sizeOnDisk
                }
                break
            case self.sendingDocument:
                do {
                    let resources = try fileUrl.resourceValues(forKeys:[.fileSizeKey])
                    let fileSize = resources.fileSize!
                    self.currentFileSendingSize = Int64(fileSize)
                }catch {
                    print("Error: \(error)")
                }
                break
                
            default:
                print("in the default")
            }
            
            let stringMsg = Utils.fileMetaData(fileUrl: fileUrl)
            let encodedDataArray = [UInt8](stringMsg.utf8)
            let result = withUnsafePointer(to: encodedDataArray.count) {
                let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
                let resultO = self.fileOutputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
                print(resultO)
                self.fileOutputstream?.write(encodedDataArray, maxLength: encodedDataArray.count)
            }
            //            print("file size \(url.fileSize)")
            //            print("writen counter \(counter)")
            var newInputStreamFile:InputStream
            newInputStreamFile = InputStream(url: fileUrl)!
            
            newInputStreamFile.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
            newInputStreamFile.open()
            let maxReadLength = 4096
            var counter = 0
            self.fileSizeForUpdater = 0
            self.curentFileSendingBytes = 0
            
            while newInputStreamFile.hasBytesAvailable {
                counter += 1
                var buffer = [UInt8](repeating: 0, count: maxReadLength) //this breaks the bytes into
                let numberOfBytesRead = newInputStreamFile.read(&buffer, maxLength : maxReadLength)
                
                if(numberOfBytesRead < maxReadLength){
                    let result = self.fileOutputstream?.write(buffer.dropLast(maxReadLength-numberOfBytesRead), maxLength: numberOfBytesRead)
                    self.curentFileSendingBytes = self.curentFileSendingBytes + numberOfBytesRead
                }else{
                    let result = self.fileOutputstream?.write(buffer, maxLength: numberOfBytesRead)
                    self.curentFileSendingBytes = self.curentFileSendingBytes + numberOfBytesRead
                    
                }
                if counter % 50 == 0{
                    DispatchQueue.main.async {
                        print("self readed size \(self.curentFileSendingBytes)")
                        self.onFileProgressUpdate50(size: Int64(self.curentFileSendingBytes))
                        self.curentFileSendingBytes = 0
                    }
                }
            }
            print("reading loop complete")
            newInputStreamFile.remove(from: RunLoop.current, forMode: RunLoop.Mode.default)
            newInputStreamFile.close()
            
        }
        
    }
}
// method for sending images and all other data
extension SendingFilesToAndroidFromIphon {
    func sendAllFilesToAndroid(){
        switch (self.sendingType) {
            
        case self.sendingImages:
            if (sendingImagesFirst && self.ImageListAssest?.count != 0) {
                
                print("images numbers \(self.ImageListAssest?.count)")
                sendingImagesFirst = false
                Comunicator.shared.sendFileTypeToAndroid(msgType: Constants.fileTypeImage)
                sendAllFilesToAndroid()
            } else {
                if (self.numberOfSendedImage < self.ImageListAssest!.count && self.ImageListAssest?.count != 0) {
                    // this is actual working lines
                    print("sended number of files \(self.numberOfSendedImage)")
                    self.readyForFile()
                } else {
                    print("VideoListAssest \(self.VideoListAssest)")
                    if(self.VideoListAssest!.count != 0){
                        print("in the video")
                        sendingType = sendingVideo
                    }else{
                        sendingType = sendingDocument
                    }
                    
                    print("image end \(sendingType) \(self.ImageListAssest?.count)")
                    sendAllFilesToAndroid()
                }
            }
            break
        case self.sendingVideo:
            if (videosSendingFirst && self.VideoListAssest?.count != 0) {
                videosSendingFirst = false
                Comunicator.shared.sendFileTypeToAndroid(msgType: Constants.fileTypeVideo)
                sendAllFilesToAndroid()
            } else {
                if (self.numberOfSendedVideo < self.VideoListAssest!.count && self.VideoListAssest?.count != 0) {
                    // this is actual working lines
                    print("sended  Videos number of files \(self.numberOfSendedVideo)")
                    self.readyForFile()
                } else {
                    print("video end")
                    if(self.documentsDataInBytes != 0){
                        sendingType = sendingDocument
                    }else{
                        sendingType = 5
                    }
                    
                    
                    sendAllFilesToAndroid()
                }
            }
            break
        case self.sendingDocument:
            print("document\(self.DocumnetUrl?.count)")
            if (documentSendingFirst && self.DocumnetUrl?.count != 0) {
                documentSendingFirst = false
                Comunicator.shared.sendFileTypeToAndroid(msgType: Constants.fileTypeDocuments)
                sendAllFilesToAndroid()
            } else {
                print("\(self.numberOfSendedDocument) < \(self.DocumnetUrl!.count) && \(self.DocumnetUrl?.count) != 0")
                if (self.numberOfSendedDocument < self.DocumnetUrl!.count && self.DocumnetUrl?.count != 0) {
                    // this is actual working lines
                    self.readyForFile()
                    
                } else {
                    print("Document end")
                    
                    self.sendingType = 5
                }
            }
            break
        default:
            DispatchQueue.main.async {
                Comunicator.shared.fileCompleted(type: 7)
                self.performSegue(withIdentifier: "SendingFileToDoneScreen", sender: self)
            }
        }
    }
}




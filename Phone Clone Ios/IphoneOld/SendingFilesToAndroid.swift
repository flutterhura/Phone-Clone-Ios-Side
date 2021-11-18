//
//  SendingFilesToAndroid.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 05/11/2021.
//

import UIKit

class SendingFilesToAndroid: UIViewController{
    
    @IBOutlet weak var totalDataUIView: UIView!
    @IBOutlet weak var documentUiView: UIView!
    
    @IBOutlet weak var videoUiView: UIView!
    @IBOutlet weak var imageUiView: UIView!
    @IBOutlet weak var toolbarHeading: UILabel!
    
    var counter = 0
    
    var VideosUrl : Array<URL>?
    var ImagesUrl : Array<URL>?
    var DocumnetUrl : Array<URL>?
    
    var totalDataInBytes :Int64 = 0
    var imagesDataInBytes :Int32 = 0
    var videoDataInBytes :Int32 = 0
    var documentsDataInBytes :Int32 = 0
    
    
    @IBOutlet weak var totalPersentageText: UILabel!
    @IBOutlet weak var imagePersentageText: UILabel!
    @IBOutlet weak var textDocumentPersentage: UILabel!
    @IBOutlet weak var videosPersentageText: UILabel!
    @IBOutlet weak var textImagesMbs: UILabel!
    @IBOutlet weak var textTotalMbs: UILabel!
    @IBOutlet weak var textDocumentsMbs: UILabel!
    @IBOutlet weak var textVideosMbs: UILabel!
    
    var fileInputstream: InputStream?
    var fileOutputstream: OutputStream?
    //image sending funtion varialbles
    var sendingImagesFirst = false ,videosSendingFirst = false ,documentSendingFirst = false
    var sendingType = 1 , sendingImages = 1 ,sendingVideo = 2 , sendingDocument = 3
    var numberOfSendedImage = 0 , numberOfSendedVideo = 0 , numberOfSendedDocument = 0
    // variables for sockets
    var host: String?
    var port: Int?
    var sendedFileSize: Int64 = 0, sendedImagesSize: Int64 = 0, sendedVideosSize: Int64 = 0 ,sendedDocumentsSize: Int64 = 0
    var currentFileSendingSize: Int64 = 0
    override func viewDidLoad() {
        super.viewDidLoad()
        Comunicator.shared.connectionDelegate = self
        Comunicator.shared.MsgDelegate = self
        self.setFontSizeMultiScreen()
    }
    override func viewDidAppear(_ animated: Bool) {
        self.sendAllFilesToAndroid()
        self.setTextToMbs()
        
    }
    
    func setTextToMbs(){
        self.textTotalMbs.text = Utils.bytesToMbs(bytes: self.totalDataInBytes)
        
        self.textImagesMbs.text = Utils.bytesToMbs(bytes: Int64(self.imagesDataInBytes))
        
        self.textVideosMbs.text = Utils.bytesToMbs(bytes: Int64(self.videoDataInBytes))
        self.textDocumentsMbs.text = Utils.bytesToMbs(bytes: Int64(self.documentsDataInBytes))
    }
    
    func readyForFile(){
        print("ready sending")
        Comunicator.shared.readyToReciveFile(type: Constants.readyToReciveAFile)
    }
    func initFileSendingConnection(filePort : Int){
        //this is port number
        Stream.getStreamsToHost(withName: self.host!, port: filePort,inputStream: &self.fileInputstream, outputStream: &self.fileOutputstream)
        //here we are going to calling a delegate function
        self.fileInputstream?.delegate = self as? StreamDelegate
        self.fileOutputstream?.delegate = self as? StreamDelegate
        self.fileInputstream?.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
        self.fileOutputstream?.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
        self.fileInputstream?.open()
        print("Here the file input stream will open")
        self.fileOutputstream?.open()
        print("file connected")
        
    }
}
// this extention is for ui views settings
extension SendingFilesToAndroid {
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
extension SendingFilesToAndroid {
    func onFileSendingStart(metaData: String) {
        print("")
    }
    
    func onFileProgressUpdate(size: Int64) {
        print("sending type \(sendingType)")
        switch(sendingType){
        case sendingImages:
            sendedImagesSize = sendedImagesSize + size
            numberOfSendedImage += 1
            DispatchQueue.main.async {
                self.sendAllFilesToAndroid()
            }
            break
        case sendingVideo:
            sendedVideosSize = sendedVideosSize + size
            numberOfSendedVideo += 1
            DispatchQueue.main.async {
                self.sendAllFilesToAndroid()
            }
            break
        case sendingDocument:
            sendedDocumentsSize = sendedDocumentsSize + size
            numberOfSendedDocument += 1
            DispatchQueue.main.async {
                self.sendAllFilesToAndroid()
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
}
// extention for msg socket connected check
extension SendingFilesToAndroid : ConnectionProtocol{
    func connected() {
        print("connected msg")
    }
    
    func disconnected() {
        
        print("disconnected msg")
    }
    
    func failed(host: String, port: Int) {
        
        print("failed msg")
    }
}
// extention for msg socket messages
extension SendingFilesToAndroid : MsgFromAndroid {
    func FileRecivingSocketFromAndroid(host: String, port: Int32) {
        self.host = host
        self.port = Int(port)
        DispatchQueue.main.async {
            self.initFileSendingConnection(filePort: Int(port))
        }
        
    }
    
    func storageFromAndroid(data: Int64) {
        
    }
}
// file delegate extention
extension SendingFilesToAndroid : StreamDelegate{
    
    func stream(_ aStream: Stream, handle eventCode: Stream.Event)
    {
        var blockBackGround = BlockOperation()
        blockBackGround.addExecutionBlock {
            print("in the delegate")
            switch eventCode {
                // this enevt code is for the connection
            case Stream.Event.openCompleted :
                if aStream === self.fileOutputstream{
                    print("output stream is opened mean connected")
                    switch(self.sendingType){
                    case self.sendingImages:
                        print("sending the image")
                        self.sentFileToAndroid(fileUrl: self.ImagesUrl![self.numberOfSendedImage])
                        break
                    case self.sendingVideo:
                        self.sentFileToAndroid(fileUrl: self.VideosUrl![self.numberOfSendedVideo])
                        break
                    case self.sendingDocument:
                        self.sentFileToAndroid(fileUrl: self.DocumnetUrl![self.numberOfSendedDocument])
                        break
                    default:
                        print("in the default method")
                    }
               
                }
                print("input stream is opened mean connected")
                break
            case Stream.Event.errorOccurred:
                if aStream === self.fileOutputstream{
                    print("error ocure mean connection is not establised")
                }
                print("error ocure mean connection is not establised input")
                break
            case Stream.Event.endEncountered:
                if aStream === self.fileInputstream{
                    print("end encounted mean socket is closed")
                    self.onFileProgressUpdate(size: self.currentFileSendingSize)
                }
                print("end encounted mean socket is closed")
                break
            case Stream.Event.hasSpaceAvailable:
                if aStream === self.fileOutputstream{
                    print("output stream has space")
                }
                print("input stream has space")
                break
            case Stream.Event.hasBytesAvailable:
                if aStream === self.fileOutputstream{
                    print("out put stream have bytes")
                }
                if aStream === self.fileInputstream {
                    print("file input stream have bytes mean that data is comming ")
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
        OperationQueue().addOperation(blockBackGround)
        
    }
}
// this extention is for the sending file
extension SendingFilesToAndroid {
    
    func sentFileToAndroid(fileUrl : URL){
        print("in the file sending funtion")
        print("file url \(fileUrl)")
        self.currentFileSendingSize = Int64(fileUrl.fileSize)
        let stringMsg = Utils.fileMetaData(fileUrl: fileUrl)
        print("string meta data \(stringMsg)")
        let encodedDataArray = [UInt8](stringMsg.utf8)
        let result = withUnsafePointer(to: encodedDataArray.count) {
            let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
            let resultO = self.fileOutputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
            print(resultO)
            self.fileOutputstream?.write(encodedDataArray, maxLength: encodedDataArray.count)
        }
        readFileAndSend(url: fileUrl)
        
        func readFileAndSend(url: URL) {
            counter += 1
            print("file size \(url.fileSize)")
            print("writen counter \(counter)")
            var newInputStreamFile:InputStream
            newInputStreamFile = InputStream(url: url)!
            
            newInputStreamFile.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
            newInputStreamFile.open()
            let maxReadLength = 1024
            
            var counter = 0
            
            while newInputStreamFile.hasBytesAvailable {
                counter += 1
                print("avalable \(counter)")
                var buffer = [UInt8](repeating: 0, count: maxReadLength) //this breaks the bytes into groups of 4 bytes
                let numberOfBytesRead = newInputStreamFile.read(&buffer, maxLength : maxReadLength)
                
                print("numberOfBytesRead \(numberOfBytesRead)")
                print("\(buffer) buffer count buffer \(buffer.count)")
                if(numberOfBytesRead < maxReadLength){
                    let result = fileOutputstream?.write(buffer.dropLast(maxReadLength-numberOfBytesRead), maxLength: numberOfBytesRead)
                    print("bytes written \(result) count \(counter) in true")
                }else{
                    let result = fileOutputstream?.write(buffer, maxLength: numberOfBytesRead)
                    print("bytes written \(result) count \(counter) in false")
                }
               
                
                
                
            }
            print("reading loop complete")
            newInputStreamFile.close()
        }
        
        
    }
}
// method for sending images
extension SendingFilesToAndroid {
    func sendAllFilesToAndroid(){
        switch (self.sendingType) {
        case sendingType:
            if (sendingImagesFirst && self.ImagesUrl?.count != 0) {
                print("images numbers \(self.ImagesUrl?.count)")
                sendingImagesFirst = false
                Comunicator.shared.sendFileTypeToAndroid(msgType: Constants.fileTypeImage)
                sendAllFilesToAndroid()
            } else {
                if (self.numberOfSendedImage < self.ImagesUrl!.count) {
                    // this is actual working lines
                    print("sended number of files \(self.numberOfSendedImage)")
                    self.readyForFile()
                } else {
                    print("image end")
//                    sendingType = sendingVideo
//                    sendAllFilesToAndroid()
                }
            }
            break
        case sendingVideo:
            if (videosSendingFirst && self.VideosUrl?.count != 0) {
                videosSendingFirst = false
                Comunicator.shared.sendFileTypeToAndroid(msgType: Constants.fileTypeVideo)
                sendAllFilesToAndroid()
            } else {
                if (self.numberOfSendedVideo < self.VideosUrl!.count) {
                    // this is actual working lines
                    self.readyForFile()
                } else {
                    print("video end")
                    sendingType = sendingDocument
                    sendAllFilesToAndroid()
                }
            }
            break
        case sendingDocument:
            if (documentSendingFirst && self.DocumnetUrl?.count != 0) {
                documentSendingFirst = false
                Comunicator.shared.sendFileTypeToAndroid(msgType: Constants.fileTypeDocuments)
                sendAllFilesToAndroid()
            } else {
                if (self.numberOfSendedDocument < self.DocumnetUrl!.count) {
                    // this is actual working lines
                    self.readyForFile()
                    
                } else {
                    print("Document end")
                    
                    self.sendingType = 5
                }
            }
            break
        default:
            print("default")
        }
    }
}




//protocol fileSocketConnection{
//    func fileSocketConnected()
//    func fileSocketDisconnected()
//    func fileSocketFailed(host:String , port :Int)
//}
//protocol FileSendingProtocol {
//
//    func onFileSendingStart(metaData : String)
//    func onFileProgressUpdate(size : Int64)
//    func onFileSendingFailed(metaData : String , error :String)
//    func onFileSendedComplete(metaData : String)
//}

//
//private void sentAllFilesToIos(Communicator communicator) {
//      switch (sendingType) {
//          case sendingImages:
//              if (sendingImagesFirst && imageList.size() != 0) {
//                  sendingImagesFirst = false;
//                  communicator.sendMessageToIos(Consts.fileSendingTypeFolder, Consts.fileSendingTypeImage);
//                  sentAllFilesToIos(communicator);
//              } else {
//                  if (numberOfSentImages < imageList.size()) {
//                      // this is actual working lines
//                      String fileString = imageList.get(numberOfSentImages);
//
//                      File file = new File(fileString);
//                      if (file.exists()) {
//                          sentFileToIphone(communicator, file);
//                      }
//                  } else {
//                      System.out.println("image end");
//                      sendingType = videosSending;
//                    sentAllFilesToIos(communicator);
//                  }
//              }
//              break;
//          case videosSending:
//              System.out.println("Video Start");
//              if (videosSendingFirst && videosList.size() != 0) {
//                  System.out.println("Video First");
//                  videosSendingFirst = false;
//                  communicator.sendMessageToIos(Consts.fileSendingTypeFolder, Consts.fileSendingTypeVideo);
//                  sentAllFilesToIos(communicator);
//              } else {
//                  if (numberOfSentVideos < videosList.size()) {
//                      String fileString = videosList.get(numberOfSentVideos);
//                      File file = new File(fileString);
//                      if (file.exists()) {
//                          sentFileToIphone(communicator, file);
//                      }
//                  } else {
//                      sendingType = audiosSending;
//                      sentAllFilesToIos(communicator);
//                  }
//              }
//              break;
//          case audiosSending:
//              if (audiosSendingFirst && audioList.size() != 0) {
//                  audiosSendingFirst = false;
//                  communicator.sendMessageToIos(Consts.fileSendingTypeFolder, Consts.fileSendingTypeAudio);
//                  sentAllFilesToIos(communicator);
//              } else {
//                  if (numberOfSentAudio < audioList.size()) {
//                      String fileString = audioList.get(numberOfSentAudio);
//                      File file = new File(fileString);
//                      if (file.exists()) {
//                          sentFileToIphone(communicator, file);
//                      }
//                  } else {
//                      sendingType = documentSending;
//                      sentAllFilesToIos(communicator);
//                  }
//              }
//              break;
//          case documentSending:
//              if (documentSendingFirst && documentList.size() != 0) {
//                  System.out.println("Document Started");
//                  documentSendingFirst = false;
//                  communicator.sendMessageToIos(Consts.fileSendingTypeFolder, Consts.fileSendingTypeDocuments);
//                  sentAllFilesToIos(communicator);
//              } else {
//                  if (numberOfSentDocument < documentList.size()) {
//                      String fileString = documentList.get(numberOfSentDocument);
//                      File file = new File(fileString);
//                      if (file.exists()) {
//                          sentFileToIphone(communicator, file);d
//                      } else {
//                          System.out.println("File is not present");
//                      }
//                  } else {
//                      new Thread(new Runnable() {
//                          @Override
//                          public void run() {
//                              communicator.sendMessageToIos(Consts.completed, Consts.completed);
//                          }
//                      }).start();
//                      startActivity(new Intent(FileTransferingScreen.this, DoneActivity.class));
//                      finish();
//                  }
//              }
//              break;
//          default:
//              System.out.println("default");
//              break;
//      }
//
//  }

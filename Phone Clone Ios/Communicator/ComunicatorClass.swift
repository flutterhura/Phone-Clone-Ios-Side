//
//  ComunicatorClass.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 06/11/2021.
//

import Foundation
import UIKit


protocol ConnectionProtocol {
    func connected()
    func connectionFailed()
    func disconnected()
    func failed(host:String , port :Int)
}
protocol MsgFromAndroid {
    func storageFromAndroid (data :Int64)
    func SocketFromAndroidForFile(host : String,port : Int32)
    func transferCompleted()
    func numberOfFiles(noFiles:Int32)
    func fileFolder(folderName : String)
    func sentIphoneStorageAgainToAndroid()
}
protocol clickForTransfer{
    func oldPhoneClickFromAndroid()
    func newPhoneClickFromAndroid()
}
class Comunicator : NSObject,StreamDelegate{
    //    var description: String
    var connectionDelegate : ConnectionProtocol?
    var clickTransfer : clickForTransfer?
    var MsgDelegate : MsgFromAndroid?
    private let queue =
    DispatchQueue(label: "com.hura.phonecloneios.project",
                  attributes: .concurrent)
    // messages socket
    var inputstream: InputStream?
    var outputstream: OutputStream?
    // file sending socket
    var fileInputstream: InputStream?
    var fileOutputstream: OutputStream?
    var host: String?
    var port: Int?
    var completeFile : Data?
    var counterDelegate:Int32 = 0,counterWrite:Int32=0
    static let shared = Comunicator()
    private override init(){}
    func initMsgSocket(ip:String , portshost:Int)
    {
        print("msg socket thread \(Thread.current)")
        
        self.host = ip     //this is IP number passing as string
        self.port = portshost               //this is port number
        Stream.getStreamsToHost(withName: self.host!, port: self.port!,inputStream: &self.inputstream, outputStream: &self.outputstream)
        //here we are going to calling a delegate function
        self.inputstream?.delegate = self as? StreamDelegate
        self.outputstream?.delegate = self as? StreamDelegate
        self.inputstream?.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
        self.outputstream?.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
        self.inputstream?.open()
        print("Here the input stream will open")
        self.outputstream?.open()
        print("connected")
        
        
    }
    func closeNetworkConnection() {
        do{inputstream?.close()}catch{}
        do{outputstream?.close()}catch{}
        do{fileInputstream?.close()}catch{}
        do{fileOutputstream?.close()}catch{}
        
    }
    func stream(_ aStream: Stream, handle eventCode: Stream.Event)
    {
        
        queue.async {
            print("in the stream delegate \(Thread.current)")
            print("we are in delegate method")
            print("EventCode = \(eventCode)")
            switch (eventCode)
            {
            case Stream.Event.openCompleted:
                if(aStream == self.outputstream)
                {
                    self.connectionDelegate?.connected()
                    print("output:OutPutStream opened")
                }else if aStream === self.inputstream {
                    print("client accepte")
                    
                    print("Input = openCompleted")
                }
                
                
                break
                
            case Stream.Event.errorOccurred:
                // this method whill run when the connection is not established
                
                if(aStream === self.outputstream)
                {
                    print(" message output:Error Occurred\n")
                    
                }else if aStream === self.inputstream {
                    self.connectionDelegate?.connectionFailed()
                    print("message Input : Error Occurred\n")
                }
                
                
                break
                
            case Stream.Event.endEncountered:
                // this method runs when socket is closed
                if(aStream === self.outputstream)
                {
                    print("output:endEncountered\n")
                }else if aStream === self.inputstream{
                    print("erroe input")
                    
                    print("Input = endEncountered\n")
                    self.connectionDelegate?.connectionFailed()
                }
                
                break
            case Stream.Event.hasSpaceAvailable:
                if(aStream === self.outputstream)
                {
                    print("output:hasSpaceAvailable\n")
                }else if aStream === self.inputstream{
                    print("message Input = hasSpaceAvailable\n")
                }
                if aStream === self.fileOutputstream{
                    print("file out = hasSpaceAvailable\n")
                }else if aStream === self.fileInputstream{
                    print("file Input = hasSpaceAvailable\n")
                }
                
                break
                
            case Stream.Event.hasBytesAvailable:
                if(aStream === self.outputstream)
                {
                    print("output:hasBytesAvailable\n")
                }
                if aStream === self.inputstream
                {
                    if ((self.inputstream?.hasBytesAvailable) != nil){
                        print("Input:hasBytesAvailable\n")
                        var buffer = [UInt8](repeating: 0, count: 1) //this breaks the bytes into groups of
                        self.inputstream?.read(&buffer, maxLength: 1)
                        let dataa = Data(_: buffer)
                        for data in dataa {
                            print("type \(data)")
                            switch data {
                            case Constants.sentMsgAgainToAndroid:
                                self.MsgDelegate?.sentIphoneStorageAgainToAndroid()
                                break
                            case Constants.androidTotalStorageType:
                                do{
                                    if ((self.inputstream?.hasBytesAvailable) != nil){
                                        self.MsgDelegate?.storageFromAndroid(data: self.resolveLong())
                                    }
                                }
                                catch{}
                                break
                            case Constants.readyFileSocketFromAndroid:
                                do{
                                    if ((self.inputstream?.hasBytesAvailable) != nil){
                                        self.MsgDelegate?.SocketFromAndroidForFile(host: self.host!,port: self.resolveInt())
                                    }
                                    
                                }catch{}
                                
                                break
                                //file reciving msg
                            case Constants.complete:
                                self.MsgDelegate?.transferCompleted()
                                break
                            case Constants.numberOfFiles:
                                if ((self.inputstream?.hasBytesAvailable) != nil){
                                    self.MsgDelegate?.numberOfFiles(noFiles: self.resolveInt())
                                }
                                break
                            case Constants.fileTypeImage:
                                self.MsgDelegate?.fileFolder(folderName: Constants.imageFolder)
                                break
                            case Constants.fileTypeDocuments:
                                self.MsgDelegate?.fileFolder(folderName: Constants.documentsFolder)
                                break
                            case Constants.fileTypeVideo:
                                self.MsgDelegate?.fileFolder(folderName: Constants.videoFolder)
                                break
                            case Constants.fileTypeAudio:
                                self.MsgDelegate?.fileFolder(folderName: Constants.audioFolder)
                                break
                            case Constants.oldClick:
                                self.clickTransfer?.oldPhoneClickFromAndroid()
                                break
                            case Constants.newClick:
                                self.clickTransfer?.newPhoneClickFromAndroid()
                                break
                            default :
                                print("in the default")
                                break
                            }
                        }
                        
                    }
                    
                }
                
                
                break
                
            default:
                print("default block")
            }
        }
        
    }
    func sentIphoneClick(clickType:UInt8){
        queue.async {
            withUnsafePointer(to: clickType) {
                let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
                self.outputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
            }
        }
        
    }
    func sendFileTypeToAndroid(msgType : UInt8){
        
        withUnsafePointer(to: Constants.FolderType) {
            let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
            self.outputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
            
            // INT 8 SENT ONLY ONE BYTE
        }
        switch (msgType){
            
        case Constants.fileTypeImage:
            withUnsafePointer(to: Constants.fileTypeImage) {
                let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
                self.outputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
                
                // INT 8 SENT ONLY ONE BYTE
            }
            break
        case Constants.fileTypeVideo:
            withUnsafePointer(to: Constants.fileTypeVideo) {
                let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
                self.outputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
                
                // INT 8 SENT ONLY ONE BYTE
            }
            break
        case Constants.fileTypeDocuments:
            withUnsafePointer(to: Constants.fileTypeDocuments) {
                let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
                self.outputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
                
                // INT 8 SENT ONLY ONE BYTE
            }
            break
        default:
            print("default")
        }
    }
    func resolveLong() -> Int64 {
        var buffer = [UInt8](repeating: 0, count: 8) //this breaks the bytes into groups of
        self.inputstream?.read(&buffer, maxLength: 8)
        print("buffer \(buffer)")
        var dataa = Data(_: buffer)
        dataa.reverse()
        let number = dataa.withUnsafeBytes( {(pointer: UnsafeRawBufferPointer) -> Int64 in
            return pointer.load(as: Int64.self)
        })
        print("long \(number)")
        //        return number
        return number
        
    }
    func resolveInt() -> Int32 {
        
        var buffer = [UInt8](repeating: 0, count: 4)
        
        //this breaks the bytes into groups of
        if self.inputstream != nil{
            self.inputstream?.read(&buffer, maxLength: 4)
        }
        var dataa = Data(_: buffer)
        dataa.reverse()
        let number = dataa.withUnsafeBytes( {(pointer: UnsafeRawBufferPointer) -> Int32 in
            return pointer.load(as: Int32.self)
        })
        print("integer \(number)")
        return number
    }
    func sentIphoneSize(type:Int8,size:Int64)  {
        queue.async {
            // int 2 is for the switch check in the
            let result = withUnsafePointer(to: type) {
                let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
                let resultO = self.outputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
                print(resultO)
                // INT 8 SENT ONLY ONE BYTE
            }
            
            var intSize = size
            let resultSize = withUnsafePointer(to: &intSize) {
                let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
                let resultL = self.outputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int64>.size)
                // INT 8 SENT ONLY ONE BYTE
                print(resultL)
            }
        }
        
    }
    func fileCompleted(type:Int8)  {
        queue.async {
            // int 2 is for the switch check in the
            let result = withUnsafePointer(to: type) {
                let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
                let resultO = self.outputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
                print(resultO)
                // INT 8 SENT ONLY ONE BYTE
            }
        }
        
    }
    func readyToReciveFile(type : Int8){
        print("in the readt funtion")
        queue.async {
            let result = withUnsafePointer(to: type) {
                let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
                let resultO = self.outputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
                print("sending \(resultO)")
                // INT 8 SENT ONLY ONE BYTE
            }
        }
    }
    func requestToAndroidToSentMsgAgain(){
        withUnsafePointer(to: Constants.sentMsgAgainToAndroid) {
            let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
            self.outputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
            
            // INT 8 SENT ONLY ONE BYTE
        }
    }
    
}






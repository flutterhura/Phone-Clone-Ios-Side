//
//  ComunicatorClass.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 06/11/2021.
//

import Foundation


protocol ConnectionProtocol {
    func connected()
    func disconnected()
    func failed()
}
protocol FileSendingProtocol {
    func onFileSendingStart(metaData : String)
    func onFileProgressUpdate(size : Int64)
    func onFileSendingFailed(metaData : String , error :String)
    func onFileSendedComplete(metaData : String)
}
protocol MsgFromAndroid {
    func storageFromAndroid (data :Int64)
}



class Comunicator : NSObject{
    //    var description: String
    var connectionDelegate : ConnectionProtocol?
    var fileDelegate : FileSendingProtocol?
    var MsgDelegate : MsgFromAndroid?
    
    var inputstream: InputStream?
    var outputstream: OutputStream?
    var host: String?
    var port: Int?
    var completeFile : Data?
    var counterDelegate:Int32 = 0,counterWrite:Int32=0
    var connectionRequest = 0
    
    
    static let shared = Comunicator()
    
    private override init(){}
    
    func initNetworkCommunication(ip:String , portshost:Int)
    {

        self.connectionRequest += 1
        host = ip     //this is IP number passing as string
        port = portshost               //this is port number
        Stream.getStreamsToHost(withName: host!, port: port!,inputStream: &inputstream, outputStream: &outputstream)
        //here we are going to calling a delegate function
        inputstream?.delegate = self as? StreamDelegate
        outputstream?.delegate = self as? StreamDelegate
        inputstream?.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
        outputstream?.schedule(in: RunLoop.current, forMode: RunLoop.Mode.default)
        inputstream?.open()
        
        print("Here the input stream will open")
        outputstream?.open()
        print("connected")
    }
    
    
}

extension Comunicator : StreamDelegate {
    func stream(_ aStream: Stream, handle eventCode: Stream.Event)
    {
        
        print("we are in delegate method")
        print("EventCode = \(eventCode)")
        switch (eventCode)
        {
        case Stream.Event.openCompleted:
            if(aStream == outputstream)
            {
                self.connectionDelegate?.connected()
                print("output:OutPutStream opened")
            }
            print("client accepte")
            
            print("Input = openCompleted")
            break
            
        case Stream.Event.errorOccurred:
            
            if(aStream === outputstream)
            {
                print("output:Error Occurred\n")
                
            }
            
            self.connectionDelegate?.disconnected()
            print("Input : Error Occurred\n")
            break
            
        case Stream.Event.endEncountered:
            if(aStream === outputstream)
            {
                print("output:endEncountered\n")
            }
          
                print("erroe input")
                sleep(2)
                if self.connectionRequest < 6{
                    self.initNetworkCommunication(ip: self.host!, portshost: self.port!)
                }else {
                    print("in the else part of connection request")
                }
            
            self.connectionDelegate?.failed()
            print("Input = endEncountered\n")
            break
            
        case Stream.Event.hasSpaceAvailable:
            if(aStream === outputstream)
            {
                print("output:hasSpaceAvailable\n")
            }
            
            print("Input = hasSpaceAvailable\n")
            break
            
        case Stream.Event.hasBytesAvailable:
            if(aStream === outputstream)
            {
                print("output:hasBytesAvailable\n")
            }
            if aStream === inputstream
            {
                
                print("Input:hasBytesAvailable\n")
                var buffer = [UInt8](repeating: 0, count: 1) //this breaks the bytes into groups of
                inputstream?.read(&buffer, maxLength: 1)
                var dataa = Data(bytes: buffer)
                for data in dataa {
                    switch data {
                    case Constants.androidTotalStorageType:
                        self.MsgDelegate?.storageFromAndroid(data: self.resolveLong())
                        break
                    default :
                        break
                    }
                }
                
            }
            
            break
            
        default:
            print("default block")
        }
    }
}
extension Comunicator {
    func resolveLong() -> Int64 {
        var buffer = [UInt8](repeating: 0, count: 8) //this breaks the bytes into groups of
        self.inputstream?.read(&buffer, maxLength: 8)
        var dataa = Data(bytes: buffer)
        dataa.reverse()
        let number = dataa.withUnsafeBytes( {(pointer: UnsafeRawBufferPointer) -> Int64 in
            return pointer.load(as: Int64.self)
        })
        print("long \(number)")
        //        return number
        return number
    }
    func sentIphoneSize(type:Int8,size:Int64)  {
        // int 2 is for the switch check in the
        
        let result = withUnsafePointer(to: type) {
            let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
            self.outputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int8>.size)
            // INT 8 SENT ONLY ONE BYTE
        }
        print(result)
        var intSize = size
        let resultSize = withUnsafePointer(to: &intSize) {
            let unsafePointer8 = $0.withMemoryRebound(to: UInt8.self, capacity: 1, {$0})
            self.outputstream?.write(unsafePointer8, maxLength: MemoryLayout<Int64>.size)
            // INT 8 SENT ONLY ONE BYTE
        }
        print(resultSize)
    }
}

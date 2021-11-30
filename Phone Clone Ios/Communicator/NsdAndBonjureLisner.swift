//
//  NsdAndBonjureLisner.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 29/11/2021.
//

import Foundation
protocol connectionLisner{
    func getIpAndPort (ip : String, port : Int)
}
class NsdAndBonjureLisner : NSObject{
    //variables of lissning service
    let bonjourBrowser = NetServiceBrowser()
    var discoveredService: NetService?
    private let queue =
    DispatchQueue(label: "com.hura.phonecloneios.project.bonjure",
                  attributes: .concurrent)
    var connectionLisnerCallback : connectionLisner?
    // this thing make it a singolton class
    static let shared = NsdAndBonjureLisner()
    var firstTime = true
    func startDiscovery() {
        if firstTime {
            queue.async {
                print("first time")
                self.bonjourBrowser.delegate = self
                self.bonjourBrowser.searchForServices(ofType: "_http._tcp.", inDomain: "local")
            }
          
            firstTime = false
        }
        
        print("every time")
    }
    
}
extension NsdAndBonjureLisner : NetServiceBrowserDelegate, NetServiceDelegate {
    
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
        print(ipAddress)
        // this is service name use this is the condition
        print(sender.name)
        
        print(sender.port)
        print(sender.txtRecordData()?.base64EncodedString())
        
        if sender.name=="phoneClone"{
            print(ipAddress)
            print(sender.port)
            print("in the singolton class")
            self.connectionLisnerCallback?.getIpAndPort(ip: ipAddress, port: sender.port)
            //            initNetworkCommunication(ip: ipAddress, portshost: sender.port)
            
        }
        
        
    }
    
}

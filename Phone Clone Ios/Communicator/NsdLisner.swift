//
//  NsdLisner.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 04/12/2021.
//
protocol serviceLisner{
    func getIpAndPort (ip : String, port : Int)
}
import Foundation
class NsdLisner :NSObject{
    let bonjourBrowser = NetServiceBrowser()
    var discoveredService: NetService?
    var serviceLisnerCall : serviceLisner?
    var bonjourServices = [NetService]()
    var firstTime = true
    static let shared = NsdLisner()
    private let queue =
    DispatchQueue(label: "com.hura.phonecloneios.project.nsd",
                  attributes: .concurrent)
    func startDiscovery() {
        if firstTime{
            queue.async {
                print("first time")
                self.bonjourBrowser.delegate = self
                self.bonjourBrowser.searchForServices(ofType: "_http._tcp.", inDomain: "local")
                self.discoveredService?.startMonitoring()
            }
        }
            firstTime = false
        
        print("every time")
    }

    
    
}
extension NsdLisner : NetServiceBrowserDelegate, NetServiceDelegate {
    
    func netServiceBrowser(_ browser: NetServiceBrowser, didFind service: NetService, moreComing: Bool) {
        discoveredService = service
        discoveredService?.delegate = self
        discoveredService?.resolve(withTimeout: 40)
        print("discoveredService \(discoveredService)")
    }
    func netServiceBrowser(_ browser: NetServiceBrowser, didNotSearch errorDict: [String : NSNumber]) {
        print("errorDict \(errorDict)")
    }
    func netServiceBrowser(_ browser: NetServiceBrowser, didRemove service: NetService, moreComing: Bool) {
        print("service \(service)")
        self.bonjourServices.removeAll { $0.name == service.name }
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
            self.serviceLisnerCall?.getIpAndPort(ip: ipAddress, port: sender.port)
            //            initNetworkCommunication(ip: ipAddress, portshost: sender.port)
            
        }
        
        
    }
    
}

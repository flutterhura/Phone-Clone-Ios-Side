//
//  QrCodeScannerViewController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 10/09/2021.

import UIKit
import AVFoundation
import MultipeerConnectivity
import NetworkExtension
import Foundation
import SystemConfiguration.CaptiveNetwork
import Network

class QrCodeScannerViewController: UIViewController {
    var androidIncommingData :Int64 = 0
    //variables of lissning service
    let bonjourBrowser = NetServiceBrowser()
    var discoveredService: NetService?
    var SSIDname: String? = "0"
    var incommingType: String?
    var avCaptureSession: AVCaptureSession!
    var avPreviewLayer: AVCaptureVideoPreviewLayer!
    @IBOutlet weak var animationView: UIView!
    var mon: NWPathMonitor = NWPathMonitor()
    var queue = DispatchQueue(label: "Monitor")
    @IBOutlet weak var AllScrrenCameraView: UIView!
    @IBOutlet weak var viewForScanner: UIView!
    var qrCode = 0
    var checkForDestination: Character?
    override func viewDidLoad() {
        super.viewDidLoad()
        qrCode += 1
        print("qrcode \(qrCode)")
        avCaptureSession = AVCaptureSession()
        DispatchQueue.main.asyncAfter(deadline: .now()) {
            guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else {
                self.failedTheQrCode()
                return
            }
            let avVideoInput: AVCaptureDeviceInput
            
            do {
                avVideoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
            } catch {
                self.failedTheQrCode()
                return
            }
            
            if (self.avCaptureSession.canAddInput(avVideoInput)) {
                self.avCaptureSession.addInput(avVideoInput)
            } else {
                self.failedTheQrCode()
                return
            }
            
            let metadataOutput = AVCaptureMetadataOutput()
            
            if (self.avCaptureSession.canAddOutput(metadataOutput)) {
                self.avCaptureSession.addOutput(metadataOutput)
                
                metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
                metadataOutput.metadataObjectTypes = [.ean8, .ean13, .pdf417, .qr]
            } else {
                self.failedTheQrCode()
                return
            }
            
            self.avPreviewLayer = AVCaptureVideoPreviewLayer(session: self.avCaptureSession)
            self.avPreviewLayer.frame = self.viewForScanner.layer.bounds
            self.avPreviewLayer.videoGravity = .resizeAspectFill
            self.viewForScanner.layer.addSublayer(self.avPreviewLayer)
            self.AllScrrenCameraView.isHidden = true
            self.avCaptureSession.startRunning()
            self.createScanningFrame()
            self.createScanningIndicator()
            
        }
    }
    
    func startDiscovery() {
        bonjourBrowser.delegate = self
        self.bonjourBrowser.searchForServices(ofType: "_http._tcp.", inDomain: "local")
    }
    func stopDiscovery() {
        self.bonjourBrowser.stop()
    }
    @IBAction func backButton(_ sender: UIButton) {
        
        //        self.performSegue(withIdentifier: "QrCodeToFilePicker", sender: self)
        //      dismiss(animated: true)
    }
    func createScanningIndicator() {
        
        let height: CGFloat = 15
        let opacity: Float = 0.4
        let topColor = UIColor.green.withAlphaComponent(0)
        let bottomColor = UIColor.green
        
        let layer = CAGradientLayer()
        layer.colors = [topColor.cgColor, bottomColor.cgColor]
        layer.opacity = opacity
        
        let squareWidth = animationView.frame.width * 0.6
        let xOffset = animationView.frame.width * 0.2
        let yOffset = animationView.frame.midY - (squareWidth / 2)
        layer.frame = CGRect(x: xOffset, y: yOffset, width: squareWidth, height: height)
        
        self.animationView.layer.insertSublayer(layer, at: 0)
        
        let initialYPosition = layer.position.y
        let finalYPosition = initialYPosition + squareWidth - height
        let duration: CFTimeInterval = 2
        
        let animation = CABasicAnimation(keyPath: "position.y")
        animation.fromValue = initialYPosition as NSNumber
        animation.toValue = finalYPosition as NSNumber
        animation.duration = duration
        animation.repeatCount = .infinity
        animation.isRemovedOnCompletion = false
        
        layer.add(animation, forKey: nil)
    }
    func createScanningFrame() {
        
        let lineLength: CGFloat = 15
        let squareWidth = animationView.frame.width * 0.6
        let topLeftPosX = animationView.frame.width * 0.2
        let topLeftPosY = animationView.frame.midY - (squareWidth / 2)
        let btmLeftPosY = animationView.frame.midY + (squareWidth / 2)
        let btmRightPosX = animationView.frame.midX + (squareWidth / 2)
        let topRightPosX = animationView.frame.width * 0.8
        
        let path = UIBezierPath()
        
        //top left
        path.move(to: CGPoint(x: topLeftPosX, y: topLeftPosY + lineLength))
        path.addLine(to: CGPoint(x: topLeftPosX, y: topLeftPosY))
        path.addLine(to: CGPoint(x: topLeftPosX + lineLength, y: topLeftPosY))
        
        //bottom left
        path.move(to: CGPoint(x: topLeftPosX, y: btmLeftPosY - lineLength))
        path.addLine(to: CGPoint(x: topLeftPosX, y: btmLeftPosY))
        path.addLine(to: CGPoint(x: topLeftPosX + lineLength, y: btmLeftPosY))
        
        //bottom right
        path.move(to: CGPoint(x: btmRightPosX - lineLength, y: btmLeftPosY))
        path.addLine(to: CGPoint(x: btmRightPosX, y: btmLeftPosY))
        path.addLine(to: CGPoint(x: btmRightPosX, y: btmLeftPosY - lineLength))
        
        //top right
        path.move(to: CGPoint(x: topRightPosX, y: topLeftPosY + lineLength))
        path.addLine(to: CGPoint(x: topRightPosX, y: topLeftPosY))
        path.addLine(to: CGPoint(x: topRightPosX - lineLength, y: topLeftPosY))
        
        let shape = CAShapeLayer()
        shape.path = path.cgPath
        shape.strokeColor = UIColor.white.cgColor
        shape.lineWidth = 3
        shape.fillColor = UIColor.clear.cgColor
        
        self.animationView.layer.insertSublayer(shape, at: 0)
    }
    
    func failedTheQrCode() {
        let ac = UIAlertController(title: "Scanner not supported", message: "Please use a device with a camera. Because this device does not support scanning a code", preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "OK", style: .default))
        present(ac, animated: true)
        avCaptureSession = nil
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if (avCaptureSession?.isRunning == false) {
            avCaptureSession.startRunning()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if (avCaptureSession?.isRunning == true) {
            avCaptureSession.stopRunning()
        }
    }
    
    override var prefersStatusBarHidden: Bool {
        return true
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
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
    //make network in ios and android using stream
    // or with other device using sockets
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier == "QrCodeToFilePicker") {
            let getFile = segue.destination as! GetAllFilesController
            print("storage from android \(self.androidIncommingData)")
            getFile.androidIncommingData = self.androidIncommingData
            
        }
    }
}

extension QrCodeScannerViewController : AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
            
            found(code: stringValue)
        }
        
    }
    func getWiFiSsid() -> String? {
        var ssid: String?
        if let interfaces = CNCopySupportedInterfaces() as NSArray? {
            for interface in interfaces {
                if let interfaceInfo = CNCopyCurrentNetworkInfo(interface as! CFString) as NSDictionary? {
                    ssid = interfaceInfo[kCNNetworkInfoKeySSID as String] as? String
                    break
                }
            }
        }
        return ssid
    }
    func found(code: String) {
        avCaptureSession.stopRunning()
        self.viewForScanner.isHidden = true
        self.AllScrrenCameraView.isHidden = false
        self.animationView.isHidden = true
        let qrCodeBackGround = BlockOperation()
        qrCodeBackGround.addExecutionBlock {
            let QrCodeSSPassword = code.components(separatedBy: "password")
            
            self.SSIDname = QrCodeSSPassword[0]
            let Password: String = QrCodeSSPassword[1]
            print("\(self.SSIDname!) \(Password)")
            let configuration = NEHotspotConfiguration.init(ssid: self.SSIDname!, passphrase: Password, isWEP: false)
            
            //        configuration.joinOnce = true
            NEHotspotConfigurationManager.shared.apply(configuration, completionHandler: {
                (error) in
                print("NEHotspotConfigurationManager error > \(String(describing: error))") 
                if error != nil {
                    if error?.localizedDescription == "already associated."
                    {
                        if self.getWiFiSsid() == self.SSIDname! {
                            OperationQueue().addOperation {
                                self.startDiscovery()
                            }
                        }
                    }
                    else{
                        print("No Connected")
                    }
                }
                else {
                    print("Connected else part")
                    // sleeo the thread for 3 secound so the socket is making connection succusfully
                    
                    print(self.getWiFiSsid())
                    if self.getWiFiSsid() == self.SSIDname! {
                        if self.checkForDestination == Constants.OldPhone{
                            OperationQueue().addOperation {
                                self.startDiscovery()
                            }
                        }
                        else {
                            self.monitorWifi(host: "un use able", port: 234)
                        }
                    }else{
                        print("not connected \(self.getWiFiSsid())")
                    }
                }
            })
            
        }
        let qOp = OperationQueue()
        qOp.addOperation(qrCodeBackGround)
    }
    func monitorWifi(host:String , port :Int){
        
        mon.pathUpdateHandler = {
            p in
            if p.status == .satisfied {
                print("ssid android \(self.SSIDname) curent \(self.getWiFiSsid()) connected")
                if self.SSIDname == self.getWiFiSsid(){
                    self.mon.cancel()
                    if self.checkForDestination == Constants.OldPhone{
                        DispatchQueue.main.async {
                            Comunicator.shared.initNetworkCommunication(ip: host, portshost: port)
                            Comunicator.shared.connectionDelegate = self
                            //            Comunicator.shared.fileDelegate = self
                            Comunicator.shared.MsgDelegate = self
                        }
                    }else if self.checkForDestination == Constants.NewPhone{
                        print("in the new phone part")
                        DispatchQueue.main.async {
                            self.performSegue(withIdentifier: "QrCodeToFileReciver", sender: self)
                        }
                            
                        
                    }
                    
                }
            } else if p.status == .requiresConnection {
                
                print("ssid android \(self.SSIDname) curent \(self.getWiFiSsid()) require")
                
            } else if p.status == .unsatisfied {
                
                print("ssid android \(self.SSIDname) curent \(self.getWiFiSsid()) unsatisfy")
            } else {
                
                print("ssid android \(self.SSIDname) curent \(self.getWiFiSsid()) unknown")
            }
        }
        mon.start(queue: queue)
        
    }
    
    
    
}
extension QrCodeScannerViewController: NetServiceBrowserDelegate, NetServiceDelegate {
    func netServiceBrowser(_ browser: NetServiceBrowser, didFind service: NetService, moreComing: Bool) {
        self.discoveredService = service
        self.discoveredService?.delegate = self
        self.discoveredService?.resolve(withTimeout: 3)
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
            self.stopDiscovery()
            print(sender.port)
            self.monitorWifi(host: ipAddress, port: sender.port)
            
        }
    }
}
extension QrCodeScannerViewController : ConnectionProtocol {
    func failed(host: String, port: Int) {
        print("failed")
        //  Comunicator.shared.initNetworkCommunication(ip: host, portshost: port)
    }
    
    func connectionFailed() {
        
    }
    func connected() {
        print("connected call back")
    }
    func disconnected() {
        print("disconnected")
    }
    
}
extension QrCodeScannerViewController : MsgFromAndroid{
    func FileRecivingSocketFromAndroid(host: String, port: Int32) {
        
    }
    
    
    
    func storageFromAndroid(data: Int64) {
        print("data from android \(data)")
        DispatchQueue.main.async {
            self.androidIncommingData = data
            self.performSegue(withIdentifier: "QrCodeToFilePicker", sender: self)
            
        }
    }
    
    
}

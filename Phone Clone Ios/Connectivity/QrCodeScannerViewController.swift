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
import Lottie
import SystemConfiguration.CaptiveNetwork
import Network

class QrCodeScannerViewController: UIViewController {
    
    var host : String = ""
    var port: Int = 0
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
    @IBOutlet weak var connectingLable: UILabel!
    var checkForDestination: UInt8?
    // animation background
    @IBOutlet weak var animationBackground: UIView!
    @IBOutlet weak var androidUiView: UIView!
    @IBOutlet weak var iphoneUiView: UIView!
    @IBOutlet weak var lotiAnimationOfConnection: AnimationView!
    var iosMsgConter = 1;
    var portsRecived = false
    var connectedWithAndroid = false
    var satisfiedConnection = false
    override func viewDidLoad() {
        super.viewDidLoad()
        print("in the view controller")
        avCaptureSession = AVCaptureSession()
        NsdLisner.shared.startDiscovery()
        NsdLisner.shared.serviceLisnerCall = self
        self.AllScrrenCameraView.isHidden = true
        self.viewForScanner.isHidden = false
        self.animationView.isHidden = false
        StartTheQrCodeScanner(firstTime: true)
        connectingDialogAnimation()
        self.monitorWifi()
    
    }
    func LoadLottieAnimation(start:Bool) {
        if start {
            connectingLable.text = "Connecting"
            lotiAnimationOfConnection.loopMode = .loop
            lotiAnimationOfConnection.play()
        }else{
            connectingLable.text = "Please Wait"
            lotiAnimationOfConnection.stop()
        }
        
    }
    func connectingDialogAnimation(){
        self.androidUiView.layer.cornerRadius = self.androidUiView.layer.bounds.width / 2
        self.androidUiView.clipsToBounds = true
        animationBackground.layer.cornerRadius = 12
        self.iphoneUiView.layer.cornerRadius = self.iphoneUiView.layer.bounds.width / 2
        self.iphoneUiView.clipsToBounds = true
        
    }
    func StartTheQrCodeScanner(firstTime:Bool){
        DispatchQueue.main.asyncAfter(deadline: .now()) {
            
            guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else {
                print("av capture device")
                self.failedTheQrCode()
                return
            }
            let avVideoInput: AVCaptureDeviceInput
            
            do {
                avVideoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
            } catch {
                print("in the av videos layer")
                self.failedTheQrCode()
                return
            }
            
            if (self.avCaptureSession.canAddInput(avVideoInput)) {
                self.avCaptureSession.addInput(avVideoInput)
            } else {
                print("av capture session")
                self.failedTheQrCode()
                return
            }
            
            let metadataOutput = AVCaptureMetadataOutput()
            
            if (self.avCaptureSession.canAddOutput(metadataOutput)) {
                self.avCaptureSession.addOutput(metadataOutput)
                
                metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
                metadataOutput.metadataObjectTypes = [.ean8, .ean13, .pdf417, .qr]
            } else {
                print("capture session in the last")
                self.failedTheQrCode()
                return
            }
            if firstTime{
                self.createScanningFrame()
                self.createScanningIndicator()
            }
            self.avPreviewLayer = AVCaptureVideoPreviewLayer(session: self.avCaptureSession)
            self.avPreviewLayer.frame = self.viewForScanner.layer.bounds
            self.avPreviewLayer.videoGravity = .resizeAspectFill
            self.viewForScanner.layer.addSublayer(self.avPreviewLayer)
            self.AllScrrenCameraView.isHidden = true
            self.avCaptureSession.startRunning()
            
        }
    }
    func startDiscovery() {
        bonjourBrowser.delegate = self
        self.bonjourBrowser.searchForServices(ofType: "_http._tcp.", inDomain: "local")
    }
    func stopDiscovery() {
        if self.bonjourBrowser != nil {
            self.bonjourBrowser.stop()
            print("nsd stoped")
        }
        
    }
    @IBAction func backButton(_ sender: UIButton) {
        showAlert(title: "Warning", msg: "Are you sure to turn off", handlerOK: {
            action in
            Comunicator.shared.fileOutputstream?.close()
            Comunicator.shared.fileInputstream?.close()
            Comunicator.shared.inputstream?.close()
            Comunicator.shared.outputstream?.close()
            self.dismiss(animated: true, completion: nil)
        },handlerNo: {_ in
            
        })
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
        let yOffset = animationView.frame.midY - (squareWidth / 1)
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
        let topLeftPosY = animationView.frame.midY - (squareWidth / 1)
        let btmLeftPosY = animationView.frame.midY + (squareWidth / 5)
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
        shape.strokeColor = UIColor.green.cgColor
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
        self.avCaptureSession.stopRunning()
        
        let qrCodeBackGround = BlockOperation()
        qrCodeBackGround.addExecutionBlock {
            print("qr \(code)")
            let QrCodeSSPassword = code.components(separatedBy: "password")
            
            
            print("\(self.checkForDestination)")
            if QrCodeSSPassword.count == 4 {
                self.SSIDname = QrCodeSSPassword[0]
                let Password: String = QrCodeSSPassword[1]
                let typeOfAndroidSelectedScreen : String = QrCodeSSPassword[2]
                let sameAppOnAndroid : String = QrCodeSSPassword[3]
                if sameAppOnAndroid == "phoneClone"{
            
                    if typeOfAndroidSelectedScreen == "new" && self.checkForDestination == Constants.oldClick{
                        DispatchQueue.main.async {
                            self.LoadLottieAnimation(start: false)
                            self.viewForScanner.isHidden = true
                            self.AllScrrenCameraView.isHidden = false
                            self.animationView.isHidden = true
                        }
                        
                        self.makeAConnectionWithHotSpot(password: Password)
                    }else if typeOfAndroidSelectedScreen == "old" && self.checkForDestination == Constants.newClick {
                        DispatchQueue.main.async {
                            self.LoadLottieAnimation(start: false)
                            self.viewForScanner.isHidden = true
                            self.AllScrrenCameraView.isHidden = false
                            self.animationView.isHidden = true
                        }
                        self.makeAConnectionWithHotSpot(password: Password)
                    }else{
                        DispatchQueue.main.async {
                            self.showAlert(title: "Warning", msg: "Transferning role is not be same on both devices", handlerOK: {
                                _ in
                                self.dismiss(animated: true, completion: nil)
                            })
                        }
                    }
                }else{
                    self.showAlert(title: "Wrong Qr Code", msg: "Plz Select Qr Code On Android Side", handlerOK: {
                        _ in
                        if (self.avCaptureSession?.isRunning == false) {
                            self.avCaptureSession = AVCaptureSession()
                            
                            self.avCaptureSession.startRunning()
                            self.StartTheQrCodeScanner(firstTime: false)
                        }
                    })
                }
                
            }
            else{
                self.showAlert(title: "Wrong Qr Code", msg: "Plz Select Qr Code On Android Side", handlerOK: {
                    _ in
                    if (self.avCaptureSession?.isRunning == false) {
                        self.avCaptureSession = AVCaptureSession()
                        
                        self.avCaptureSession.startRunning()
                        self.StartTheQrCodeScanner(firstTime: false)
                    }
                })
                
            }
            
            
            //            print("\(self.SSIDname!) \(Password) \(typeOfAndroidSelectedScreen) \(sameAppOnAndroid)")
            //            print("geting size \(QrCodeSSPassword.count)")
            
        }
        let qOp = OperationQueue()
        qOp.addOperation(qrCodeBackGround)
    }
    func makeAConnectionWithHotSpot (password:String){
        let configuration = NEHotspotConfiguration.init(ssid: self.SSIDname!, passphrase: password, isWEP: false)
        NEHotspotConfigurationManager.shared.apply(configuration, completionHandler: {
            (error) in
            print("NEHotspotConfigurationManager error > \(String(describing: error))")
            if error != nil {
                if error?.localizedDescription == "already associated."
                {
                    DispatchQueue.main.async {
                        self.LoadLottieAnimation(start: true)
                        self.viewForScanner.isHidden = true
                        self.AllScrrenCameraView.isHidden = false
                        self.animationView.isHidden = true
                    }
                    print(self.getWiFiSsid())
                    print(self.SSIDname!)
                    if self.getWiFiSsid() == self.SSIDname! {
                        self.connectedWithAndroid = true
//                        self.monitorWifi()
                        //                                      OperationQueue().addOperation {
                        //                                print("in the if")
                        //                                self.startDiscovery()
                        
                        //                            }
                    }
                    
                }
                else{
                    DispatchQueue.main.async {
                        self.showAlert(title: "Error", msg: "Connection Error Please try again", handlerOK: {
                            _ in
                            self.dismiss(animated: true, completion: nil)
                        })
                    }
                   
                    print("No Connected")
                }
            }
            else {
                print("Connected else part")
                // sleeo the thread for 3 secound so the socket is making connection succusfully
                print(self.getWiFiSsid())
                print(self.SSIDname!)
                if self.getWiFiSsid() == self.SSIDname! {
                    self.connectedWithAndroid = true
                    print("in the if")
                    DispatchQueue.main.async {
                                            self.LoadLottieAnimation(start: true)
                        self.viewForScanner.isHidden = true
                        self.AllScrrenCameraView.isHidden = false
                        self.animationView.isHidden = true
                    }
                  
                    //                        OperationQueue().addOperation {
                    //                            self.startDiscovery()
                    //                        }
                    
                    
                }
                
                //                    print(self.getWiFiSsid())
                //                    if self.getWiFiSsid() == self.SSIDname! {
                //                        if self.checkForDestination == Constants.OldPhone{
                //
                //                        }
                //                        else {
                //
                //                        }
                //                    }else{
                //                        print("not connected \(self.getWiFiSsid())")
                //                    }
            }
        })
    }
    func monitorWifi(){
        mon.pathUpdateHandler = {
            p in
            if p.status == .satisfied {
                print("ssid android \(self.SSIDname) curent \(self.getWiFiSsid()) connected")
                if self.connectedWithAndroid {
                    self.satisfiedConnection = true
                    if self.SSIDname == self.getWiFiSsid(){
                        
                        if self.portsRecived{
                            
                            self.mon.cancel()
                            print("in the connection if")
                            
                            DispatchQueue.main.async {
                                if self.port != 0{
                                    Comunicator.shared.initNetworkCommunication(ip: self.host, portshost: self.port)
                                    Comunicator.shared.connectionDelegate = self
                                    Comunicator.shared.MsgDelegate = self
                                    Comunicator.shared.clickTransfer = self
                                }else{
                                    self.showAlert(title: "Un Known Error", msg: "Plz Reconnect With Android ", handlerOK: {
                                        _ in
                                        
                                            self.navigationController!.viewControllers.removeAll()

                                        self.dismiss(animated: true, completion: nil)
                                    })
                                }
                                
                            }
                        }
                       
                        
                    }
                    else{
                        self.showAlert(title: "Error", msg: "HotsPort Is Closed On Android Side Re try Again", handlerOK: {
                            _ in
                            self.dismiss(animated: true, completion: nil)
                        })
                    }
                }
            
            } else if p.status == .requiresConnection {
                
                print("ssid android \(self.SSIDname) curent \(self.getWiFiSsid()) require")
                
            } else if p.status == .unsatisfied {
                if self.connectedWithAndroid{
                    if self.satisfiedConnection {
                        self.showAlert(title: "Un Known Error", msg: "Plz Reconnect With Android ", handlerOK: {
                            _ in
                            self.dismiss(animated: true, completion: nil)
                        })
                    }
                }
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
            self.host = ipAddress
            self.port = sender.port
            self.stopDiscovery()
            self.monitorWifi()
            print(sender.port)
            
            
        }
    }
}
extension QrCodeScannerViewController : clickForTransfer{
    func oldPhoneClickFromAndroid() {
        print("in the old")
        if self.checkForDestination == Constants.newClick{
            DispatchQueue.main.async {
                self.performSegue(withIdentifier: "QrCodeToFileReciver", sender: self)
                
            }
            
        }
    }
    
    func newPhoneClickFromAndroid() {
        print("in the new")
        if self.checkForDestination == Constants.oldClick{
            
        }
    }
    
    
}
extension QrCodeScannerViewController : ConnectionProtocol {
    func failed(host: String, port: Int) {
        print("failed")
        //  Comunicator.shared.initNetworkCommunication(ip: host, portshost: port)
    }
    
    func connectionFailed() {
        self.showAlert(title: "Un Known Error", msg: "Plz Reconnect With Android ", handlerOK: {
            _ in
            self.dismiss(animated: true, completion: nil)
        })
    }
    func connected() {
  
        if self.checkForDestination == Constants.newClick{
            DispatchQueue.main.async {
                self.performSegue(withIdentifier: "QrCodeToFileReciver", sender: self)
            }
        }
        
        print("connected call back")
    }
    func disconnected() {
        print("disconnected")
        self.showAlert(title: "Un Known Error", msg: "Plz Reconnect With Android ", handlerOK: {
            _ in
            self.dismiss(animated: true, completion: nil)
        })
    }
    
}
extension QrCodeScannerViewController : MsgFromAndroid{
    func sentIphoneStorageAgainToAndroid() {
        
    }
    
    func SocketFromAndroidForFile(host: String, port: Int32) {
        
    }
    
    func transferCompleted() {
        
    }
    
    func numberOfFiles(noFiles: Int32) {
        
    }
    
    func fileFolder(folderName: String) {
        
    }
    
    
    
    func storageFromAndroid(data: Int64) {
        print("data from android \(data)")
        if self.checkForDestination == Constants.oldClick{
            self.iosMsgConter += 1
            if self.iosMsgConter == 1{
                self.androidIncommingData = data
            }else if self.iosMsgConter == 2{
                if self.androidIncommingData == data {
                    DispatchQueue.main.async {
                        self.androidIncommingData = data
                        self.performSegue(withIdentifier: "QrCodeToFilePicker", sender: self)
                    }
                }else{
                    // request to send andoir sent msg again
                    Comunicator.shared.requestToAndroidToSentMsgAgain()
                }
                
            }else if self.iosMsgConter == 3 {
                DispatchQueue.main.async {
                    self.androidIncommingData = data
                    self.performSegue(withIdentifier: "QrCodeToFilePicker", sender: self)
                }
            }
           
        }else{
            
        }
        
    }
    
    
}
extension QrCodeScannerViewController : serviceLisner{
    func getIpAndPort(ip: String, port: Int) {
        self.host = ip
        self.port = port
        self.portsRecived = true
        print("the ip \(ip) port \(port)")
        
    }
    
    
}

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

class QrCodeScannerViewController: UIViewController {
    
    
    
    
    var avCaptureSession: AVCaptureSession!
    var avPreviewLayer: AVCaptureVideoPreviewLayer!
    @IBOutlet weak var animationView: UIView!
    
    
    @IBOutlet weak var AllScrrenCameraView: UIView!
    override func viewDidLoad() {
        super.viewDidLoad()
        avCaptureSession = AVCaptureSession()
        DispatchQueue.main.asyncAfter(deadline: .now()) {
            guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else {
                self.failed()
                return
            }
            let avVideoInput: AVCaptureDeviceInput
            
            do {
                avVideoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
            } catch {
                self.failed()
                return
            }
            
            if (self.avCaptureSession.canAddInput(avVideoInput)) {
                self.avCaptureSession.addInput(avVideoInput)
            } else {
                self.failed()
                return
            }
            
            let metadataOutput = AVCaptureMetadataOutput()
            
            if (self.avCaptureSession.canAddOutput(metadataOutput)) {
                self.avCaptureSession.addOutput(metadataOutput)
                
                metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
                metadataOutput.metadataObjectTypes = [.ean8, .ean13, .pdf417, .qr]
            } else {
                self.failed()
                return
            }
            
            self.avPreviewLayer = AVCaptureVideoPreviewLayer(session: self.avCaptureSession)
            self.avPreviewLayer.frame = self.AllScrrenCameraView.layer.bounds
            self.avPreviewLayer.videoGravity = .resizeAspectFill
            self.AllScrrenCameraView.layer.addSublayer(self.avPreviewLayer)
            self.avCaptureSession.startRunning()
            self.createScanningFrame()
            self.createScanningIndicator()
        }
    }
    
    
    @IBAction func backButton(_ sender: UIButton) {
        
        self.performSegue(withIdentifier: "QrCodeToFilePicker", sender: self)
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
    
    func failed() {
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
    
}
extension QrCodeScannerViewController : AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        avCaptureSession.stopRunning()
        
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
        let qrCodeBackGround = BlockOperation()
        qrCodeBackGround.addExecutionBlock {
            let QrCodeSSPassword = code.components(separatedBy: "password")
            
            let SSIDname: String = QrCodeSSPassword[0]
            let Password: String = QrCodeSSPassword[1]
            print("\(SSIDname) \(Password)")
            let configuration = NEHotspotConfiguration.init(ssid: SSIDname, passphrase: Password, isWEP: false)
            
            //        configuration.joinOnce = true
            NEHotspotConfigurationManager.shared.apply(configuration, completionHandler: {
                (error) in
                if error != nil {
                    if error?.localizedDescription == "already associated."
                    {
                        print("Connected")
                        self.performSegue(withIdentifier: "QrCodeToFileReciver", sender: self)
                    }
                    else{
                        print("No Connected")
                    }
                }
                else {
                    print("Connected else part")
                    // sleeo the thread for 3 secound so the socket is making connection succusfully
             sleep(3)
                    print(self.getWiFiSsid())
                    if self.getWiFiSsid() == SSIDname {
                        
                        self.performSegue(withIdentifier: "QrCodeToFileReciver", sender: self)
                    }
                    
         
                    
                }
            })
         
        
//            NEHotspotConfigurationManager.shared.apply(configuration) { (error) in
//                if error != nil {
//                    if error?.localizedDescription == "already associated."
//                    {
//                        print("Connected")
//                        self.performSegue(withIdentifier: "QrCodeToFileReciver", sender: self)
//                    }
//                    else{
//                        print("No Connected")
//                    }
//                }
//                else {
//                    print("Connected else part")
//                    // sleeo the thread for 3 secound so the socket is making connection succusfully
//                    sleep(3)
//                    self.performSegue(withIdentifier: "QrCodeToFileReciver", sender: self)
//
//
//                }
//            }
//
        }
        let qOp = OperationQueue()
        qOp.addOperation(qrCodeBackGround)
    }
   
}

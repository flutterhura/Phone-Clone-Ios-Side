//
//  GetAllFilesController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 03/09/2021.
//

import UIKit
import Photos
import Lottie
import Contacts
import MobileCoreServices
import UniformTypeIdentifiers
import NetworkExtension
import MediaPlayer
import GoogleMobileAds


class GetAllFilesController: UIViewController, UIDocumentPickerDelegate {
    
    @IBOutlet weak var buttonSent: UIButton!
    @IBOutlet weak var imageView: UIView!
    @IBOutlet weak var videosView: UIView!
    @IBOutlet weak var documentViews: UIView!
    
    @IBOutlet weak var toolbarSubTitle: UILabel!
    @IBOutlet weak var toolbarHeading: UILabel!
    @IBOutlet weak var fourSelectedText: UILabel!
    @IBOutlet weak var imageText: UILabel!
    @IBOutlet weak var videoText: UILabel!
    @IBOutlet weak var documnetText: UILabel!
    
    @IBOutlet weak var imageSizeText: UILabel!
    @IBOutlet weak var videoSizeText: UILabel!
    @IBOutlet weak var documentSizeText: UILabel!
    
    @IBOutlet weak var documentCheckBox: UIButton!
    
    var indicator: UIActivityIndicatorView? , imageIndicator : UIActivityIndicatorView?
    
    var ImageListAssest : PHFetchResult<PHAsset>?
    var VideoListAssest : PHFetchResult<PHAsset>?
    var ImageListSizes : Array<Int64>?
    var VideoListSizes : Array<Int64>?
    
    @IBOutlet weak var bannerUiView: UIView!
    var DocumnetList : Array<FileDetailsModel>?
    
    var AudioList : Array<FileDetailsModel>?
    
    var ContactList : Array<FileDetailsModel>?
    var documnetPathArray : Array<URL>?
    
    @IBOutlet weak var loadingAnimationView: AnimationView!
    
    @IBOutlet weak var selectedAllCheckBox: UIButton!
    @IBOutlet weak var imageCheckBox: UIButton!
    @IBOutlet weak var videoCheckBox: UIButton!
    
    var position:Int?
    // size of all the data in the variable
    var totalDataInBytes :Int64 = 0
    var totalDataInBytesAfterChecks :Int64 = 0
    
    var imagesDataInBytes :Int64 = 0
    var videoDataInBytes :Int64 = 0
    var documentsDataInBytes :Int64 = 0
    
    var audiosDataInBytes :Int64 = 0
    
    
    var imagesRetrived:Bool = false , videoRetrive:Bool = false
    
    var imageCheck = false , videoCheck = false ,documentCheck = false
    
    var androidIncommingData: Int64 = 0
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        UIApplication.shared.isIdleTimerDisabled = true
        print("android in comming Data \(self.androidIncommingData)")
        buttonSent.isEnabled = false
        setFontSizeMultiScreen()
        Comunicator.shared.MsgDelegate = self
        Comunicator.shared.connectionDelegate = self
        self.LoadLottieAnimation(play: false)
        AdsClassForAll.shared.loadBannerAdd()
        addBannerViewToView(AdsClassForAll.shared.bannerView)
        OperationQueue().addOperation {
            self.getPhotos()
            self.fetchAllVideos()
            print("featching complete")
        }
    }
    func addBannerViewToView(_ bannerView: GADBannerView) {
        AdsClassForAll.shared.bannerView.rootViewController = self
        self.bannerUiView.addSubview(AdsClassForAll.shared.bannerView)
    }
    @IBAction func goBackButton(_ sender: UIButton) {
        showAlert(title: "Warning", msg: "Are you sure to turn off", handlerOK: {
            action in
            Comunicator.shared.fileOutputstream?.close()
            Comunicator.shared.fileInputstream?.close()
            Comunicator.shared.inputstream?.close()
            Comunicator.shared.outputstream?.close()
            
            NEHotspotConfigurationManager.shared.removeConfiguration(forSSID: Constants.ssid!)
            self.performSegue(withIdentifier: "getAllFilesFromIphoneToMain", sender: self)
        },handlerNo: {_ in
            
        })
    }
    @IBAction func NextScreen(_ sender: UIButton) {
        print("in the next screeen")
        if !imageCheck && !videoCheck && !documentCheck{
            showToast(message: "No Data For Send", font: UIFont.systemFont(ofSize: 12))
        }else{
            var okayToMove = true
            if imageCheck{
                if imagesDataInBytes == 0{
                    okayToMove = false
                }
            }
            if videoCheck {
                if videoDataInBytes == 0{
                    okayToMove = false
                }
            }
            if documentCheck {
                if documentsDataInBytes == 0{
                    okayToMove = false
                }
            }
            if okayToMove{
                Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: totalDataInBytesAfterChecks)
                performSegue(withIdentifier: "getAllFilesToSentAllFiles", sender: self)
            }else{
                showToast(message: "You Checked Some Empty Type", font: UIFont.systemFont(ofSize: 12))
            }
            
        }
        
        print("in the sent button ")
    }
    
    
    func getAllMusic() {
        let mediaItems = MPMediaQuery.songs().items
        if mediaItems?.count ?? 0>0{
            let mediaCollection = MPMediaItemCollection(items: mediaItems!)
            print(mediaItems)
        }else{
            print("no music present")
        }
    }
    
    @IBAction func documnetsUploadButton(_ sender: UIButton) {
        selectFiles()
        
    }
    @IBAction func checkBoxSelected(_ sender: UIButton) {
        if sender.isSelected {
            self.setTextOfRemvoveText(checkedStatus: true, typeStatus: Constants.fileTypeImage)
            self.setTextOfRemvoveText(checkedStatus: true, typeStatus: Constants.fileTypeVideo)
            self.setTextOfRemvoveText(checkedStatus: true, typeStatus: Constants.fileTypeDocuments)
        }else{
            self.setTextOfRemvoveText(checkedStatus: false, typeStatus: Constants.fileTypeImage)
            self.setTextOfRemvoveText(checkedStatus: false, typeStatus: Constants.fileTypeVideo)
            self.setTextOfRemvoveText(checkedStatus: false, typeStatus: Constants.fileTypeDocuments)
        }
        if imageCheckBox.isSelected && videoCheckBox.isSelected && documentCheckBox.isSelected{
            sender.isSelected = true
        }else{
            sender.isSelected = false
        }
        
    }
    func setTextOfRemvoveText(checkedStatus:Bool,typeStatus : UInt8){
        switch typeStatus{
        case Constants.fileTypeImage:
            if checkedStatus{
                print("in the image check mean true ")
                totalDataInBytesAfterChecks = totalDataInBytes - imagesDataInBytes
                if totalDataInBytesAfterChecks < self.androidIncommingData{
                    buttonSent.isEnabled = true
                }else{
                    buttonSent.isEnabled = false
                }
                print(Utils.converByteToHumanReadable(bytes: totalDataInBytesAfterChecks))
                self.imageCheck = false
                self.imageCheckBox.isSelected = false
                self.imageSizeText.text = "0 MB"
            }else{
                
                totalDataInBytesAfterChecks = totalDataInBytes + imagesDataInBytes
                print(Utils.converByteToHumanReadable(bytes: totalDataInBytesAfterChecks))
                
                if totalDataInBytesAfterChecks < self.androidIncommingData{
                    buttonSent.isEnabled = true
                }else{
                    buttonSent.isEnabled = false
                }
                if imagesDataInBytes != 0 {
                    print("in the image check mean false ")
                    self.imageCheck = true
                    self.imageCheckBox.isSelected = true
                    self.imageSizeText.text =  Utils.converByteToHumanReadable(bytes: Int64(self.imagesDataInBytes))
                    if (videoCheckBox.isSelected && documentCheckBox.isSelected){
                        selectedAllCheckBox.isSelected=true
                    }
                }else{
                    showToast(message: "Their Is No Image", font: UIFont.systemFont(ofSize: 14))
                }
            }
            
            break
        case Constants.fileTypeVideo:
            if checkedStatus{
                
                totalDataInBytesAfterChecks = totalDataInBytes - videoDataInBytes
                print(Utils.converByteToHumanReadable(bytes: totalDataInBytesAfterChecks))
                
                if totalDataInBytesAfterChecks < self.androidIncommingData{
                    buttonSent.isEnabled = true
                }else{
                    buttonSent.isEnabled = false
                }
                self.videoCheck = false
                self.videoCheckBox.isSelected = false
                self.videoSizeText.text = "0 MB"
            }else{
                totalDataInBytesAfterChecks = totalDataInBytes + videoDataInBytes
                print(Utils.converByteToHumanReadable(bytes: totalDataInBytesAfterChecks))
                
                if totalDataInBytesAfterChecks < self.androidIncommingData{
                    buttonSent.isEnabled = true
                }else{
                    buttonSent.isEnabled = false
                }
                if videoDataInBytes != 0{
                    self.videoCheck = true
                    self.videoCheckBox.isSelected = true
                    self.videoSizeText.text =  Utils.converByteToHumanReadable(bytes: Int64(self.videoDataInBytes))
                    if (imageCheckBox.isSelected && documentCheckBox.isSelected){
                        selectedAllCheckBox.isSelected=true
                    }
                }else{
                    showToast(message: "Their Is No Video", font: UIFont.systemFont(ofSize: 14))
                    
                }
                
            }
            break
        case Constants.fileTypeDocuments:
            if checkedStatus{
                totalDataInBytesAfterChecks = totalDataInBytes - documentsDataInBytes
                print(Utils.converByteToHumanReadable(bytes: totalDataInBytesAfterChecks))
                
                if totalDataInBytesAfterChecks < self.androidIncommingData{
                    buttonSent.isEnabled = true
                }else{
                    buttonSent.isEnabled = false
                }
                self.documentCheck = false
                self.documentCheckBox.isSelected = false
                self.documentSizeText.text = "0 MB"
            }else{
                totalDataInBytesAfterChecks = totalDataInBytes + documentsDataInBytes
                print(Utils.converByteToHumanReadable(bytes: totalDataInBytesAfterChecks))
                
                if totalDataInBytesAfterChecks < self.androidIncommingData{
                    buttonSent.isEnabled = true
                }else{
                    buttonSent.isEnabled = false
                }
                if documentsDataInBytes != 0{
                    self.documentCheck = true
                    self.documentCheckBox.isSelected = true
                    self.documentSizeText.text =  Utils.converByteToHumanReadable(bytes: Int64(self.documentsDataInBytes))
                    if (videoCheckBox.isSelected && imageCheckBox.isSelected ){
                        selectedAllCheckBox.isSelected=true
                    }
                }else{
                    showToast(message: "Their Is No Document", font: UIFont.systemFont(ofSize: 14))
                    
                }
                
            }
            break
        default:
            print("in the default")
        }
    }
    @IBAction func checkBoxImage(_ sender: UIButton) {
        if sender.isSelected {
            setTextOfRemvoveText(checkedStatus: true, typeStatus: Constants.fileTypeImage)
        }else{
            setTextOfRemvoveText(checkedStatus: false, typeStatus: Constants.fileTypeImage)
            
        }
    }
    
    @IBAction func chekBoxVideo(_ sender: UIButton) {
        if sender.isSelected {
            setTextOfRemvoveText(checkedStatus: true, typeStatus: Constants.fileTypeVideo)
        }else{
            setTextOfRemvoveText(checkedStatus: false, typeStatus: Constants.fileTypeVideo)
            
        }
    }
    
    @IBAction func checkBoxDocument(_ sender: UIButton) {
        if sender.isSelected {
            setTextOfRemvoveText(checkedStatus: true, typeStatus: Constants.fileTypeDocuments)
        }else{
            setTextOfRemvoveText(checkedStatus: false, typeStatus: Constants.fileTypeDocuments)
            
        }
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
    
    func selectFiles() {
        
        
        let documentPickerController = UIDocumentPickerViewController(documentTypes: ["com.apple.iwork.pages.pages", "com.apple.iwork.numbers.numbers", "com.apple.iwork.keynote.key","public.image", "com.apple.application", "public.item", "public.content", "public.audiovisual-content", "public.movie", "public.audiovisual-content", "public.video", "public.audio", "public.text", "public.data", "public.zip-archive", "com.pkware.zip-archive", "public.composite-content"], in: .import)
        documentPickerController.delegate = self
        self.present(documentPickerController, animated: true, completion: nil)
    }
    public func documentPicker(_ controller: UIDocumentPickerViewController,
                               
                               didPickDocumentsAt urls: [URL]) {
        if nil == self.DocumnetList {
            self.DocumnetList = [FileDetailsModel]()       // << create if needed !!
        }
        if nil == self.documnetPathArray {
            self.documnetPathArray  = [URL]()       // << create if needed !!
        }
        guard let url = urls.first else {
            return
        }
        
        if (documnetPathArray!.contains(url)) {
            self.showToast(message: "Already Picked", font: .systemFont(ofSize: 12.0))
        }else{
            do {
                
                documentCheckBox.isSelected = true
                self.documentCheck = true
                
                let resources = try url.resourceValues(forKeys:[.fileSizeKey])
                
                let fileSize = resources.fileSize!
                let name: NSString=url.lastPathComponent as! NSString
                let pathExtention = name.pathExtension
                self.documentsDataInBytes = self.documentsDataInBytes + Int64(fileSize)
                
                self.documnetPathArray?.append(url)
                
                self.documentSizeText.text = Utils.converByteToHumanReadable(bytes: Int64(self.documentsDataInBytes))
                
                self.totalDataInBytes = self.totalDataInBytes + Int64(fileSize)
                self.totalDataInBytesAfterChecks = self.totalDataInBytes
                self.documentCheck = true
                if self.totalDataInBytes < self.androidIncommingData{
                    self.buttonSent.isEnabled = true
                }else{
                    self.buttonSent.isEnabled = false
                    
                }
                
            } catch {
                print("Error: \(error)")
            }
        }
        
    }
    
    
    public func documentMenu(_ documentMenu:UIDocumentMenuViewController, didPickDocumentPicker documentPicker: UIDocumentPickerViewController) {
        documentPicker.delegate = self
        present(documentPicker, animated: true, completion: nil)
    }
    
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        print("view was cancelled")
        //        dismiss(animated: true, completion: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier == "getAllFilesToSentAllFiles") {
            print("image \(self.imageCheck) video \(self.videoCheck) document \(self.documentCheck)")
            let sentFile = segue.destination as! SendingFilesToAndroidFromIphon
            if self.imageCheck && imagesDataInBytes != 0 {
                sentFile.ImageListAssest = self.ImageListAssest
                sentFile.imagesDataInBytes = self.imagesDataInBytes
            }else{
                sentFile.ImageListAssest = PHFetchResult()
                sentFile.imagesDataInBytes = 0
                
            }
            if self.videoCheck && videoDataInBytes != 0{
                sentFile.VideoListAssest = self.VideoListAssest
                sentFile.videoDataInBytes = self.videoDataInBytes
                
            }else{
                sentFile.VideoListAssest = PHFetchResult()
                sentFile.videoDataInBytes = 0
            }
            if self.documentCheck && documentsDataInBytes != 0{
                sentFile.documentsDataInBytes = self.documentsDataInBytes
                sentFile.DocumnetUrl = self.documnetPathArray
            }else{
                sentFile.documentsDataInBytes = 0
                sentFile.DocumnetUrl =  [URL]()
            }
            sentFile.totalDataInBytes = self.totalDataInBytesAfterChecks
        }
    }
    func LoadLottieAnimation(play : Bool) {
        if play {
            self.view.alpha = 0.5
            
            self.loadingAnimationView.isHidden = false
            self.loadingAnimationView.loopMode = .loop
            self.loadingAnimationView.play()
        }else {
            self.view.alpha = 1
            self.loadingAnimationView.isHidden = true
            self.loadingAnimationView.stop()
        }
        
    }
    func getPhotos() {
        var countData = 0
        PHPhotoLibrary.requestAuthorization { (status) in
            switch status {
            case .authorized:
                print("You Are Authrized To Access")
                let fetchOptions = PHFetchOptions()
                let allPhotos = PHAsset.fetchAssets(with: .image, options: fetchOptions)
                if allPhotos.count > 0 {
                    self.ImageListAssest = allPhotos
                    DispatchQueue.main.async {
                        self.LoadLottieAnimation(play: true)
                    }
                    
                    for i in 0..<allPhotos.count {
                        print("i = \(i) al \(allPhotos.count)")
                        let asset = allPhotos.object(at: i)
                        let resources = PHAssetResource.assetResources(for: asset) // your PHAssetNo
                        
                        if let resource = resources.first {
                            let unsignedInt64 = resource.value(forKey: "fileSize") as? CLong
                            let sizeOnDisk = Int64(bitPattern: UInt64(unsignedInt64!))
                            self.imagesDataInBytes = self.imagesDataInBytes + sizeOnDisk
                            print("file size\(self.imagesDataInBytes) count \(i)")
                            
                        }
                    }
                    DispatchQueue.main.async {
                        self.imageCheck = true
                        self.totalDataInBytes = self.totalDataInBytes + Int64(self.imagesDataInBytes)
                        
                        self.totalDataInBytesAfterChecks = self.totalDataInBytes
                        
                        self.LoadLottieAnimation(play: false)
                        self.imageSizeText.text = Utils.converByteToHumanReadable(bytes: Int64(self.imagesDataInBytes))
                        self.imagesRetrived = true
                        self.imageCheckBox.isSelected = true
                        print("imagesRetrived is true")
                        if self.imagesRetrived && self.videoRetrive {
                            
                            print("msg sent to android")
                            if self.totalDataInBytes < self.androidIncommingData{
                                DispatchQueue.main.async {
                                    self.buttonSent.isEnabled = false
                                }
                                Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
                                Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
                            }
                            else{
                                DispatchQueue.main.async {
                                    self.buttonSent.isEnabled = true
                                }
                                Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
                                Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
                                
                            }
                        }
                    }
                    
                }else{
                    print("no images font")
                }
            case .denied, .restricted:
                print("Not allowed")
            case .notDetermined:
                print("Not determined yet")
            case .limited:
                print("limited")
            @unknown default:
                print("default")
            }
            
        }
        print("images completed")
    }
    func fetchAllVideos()
    {
        
        PHPhotoLibrary.requestAuthorization { (status) in
            switch status {
            case .authorized:
                let fetchOptions = PHFetchOptions()
                fetchOptions.predicate = NSPredicate(format: "mediaType = %d ", PHAssetMediaType.video.rawValue )
                
                let allVideo = PHAsset.fetchAssets(with: .video, options: fetchOptions)
                print("all videos \(allVideo.count)")
                if allVideo.count > 0 {
                    DispatchQueue.main.async {
                        
                        self.LoadLottieAnimation(play: true)
                    }
                    var check = 0
                    self.VideoListAssest = allVideo
                    allVideo.enumerateObjects { (single, index, bool) in
                        print("bool \(single) index \(index)")
                        let resources = PHAssetResource.assetResources(for: single) // your PHAssetNo
                        
                        if let resource = resources.first {
                            let unsignedInt64 = resource.value(forKey: "fileSize") as? CLong
                            let sizeOnDisk = Int64(bitPattern: UInt64(unsignedInt64!))
                            self.videoDataInBytes = self.videoDataInBytes + sizeOnDisk
                            print("file size\(self.videoDataInBytes)")
                            
                        }
                        
                    }
                    DispatchQueue.main.async {
                        self.videoCheck = true
                        self.videoCheckBox.isSelected = true
                        self.totalDataInBytes = self.totalDataInBytes + Int64(self.videoDataInBytes)
                        self.totalDataInBytesAfterChecks = self.totalDataInBytes
                        self.LoadLottieAnimation(play: false)
                        self.videoSizeText.text = Utils.converByteToHumanReadable(bytes:Int64(self.videoDataInBytes))
                        self.videoRetrive = true
                        if self.imagesRetrived && self.videoRetrive {
                            self.buttonSent.isEnabled = true
                            
                            print("msg sent to android")
                            
                            Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
                            Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
                            
                        }
                    }
                    
                }else{
                    self.videoRetrive = true
                    if self.imagesRetrived && self.videoRetrive {
                        print("msg sent to android")
                        if self.totalDataInBytes < self.androidIncommingData{
                            DispatchQueue.main.async {
                                self.buttonSent.isEnabled = false
                            }
                            
                            Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
                            Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
                        }
                        else{
                            DispatchQueue.main.async {
                                self.buttonSent.isEnabled = true
                            }
                            
                            Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
                            Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
                        }
                        
                        
                    }
                }
                break
                
            case .notDetermined:
                break
            case .restricted:
                break
            case .denied:
                break
            case .limited:
                break
            @unknown default:
                print("defauilt")
                break
            }}
        
    }
}


extension GetAllFilesController : ConnectionProtocol {
    func connectionFailed() {
        print("connection failed")
        DispatchQueue.main.async {
            self.showAlert(title: "Connection Interpreted", msg: "Connection is interpreted due to un expected reasons", handlerOK: {
                action in
                Comunicator.shared.inputstream?.close()
                Comunicator.shared.outputstream?.close()
                
                NEHotspotConfigurationManager.shared.removeConfiguration(forSSID: Constants.ssid!)
                self.performSegue(withIdentifier: "getAllFilesFromIphoneToMain", sender: self)
            })
            
        }
    }
    
    func failed(host: String, port: Int) {
        
    }
    
    func connected() {
    }
    
    func disconnected() {
        print("connection ended")
        //        DispatchQueue.main.async {
        //            self.dismiss(animated: true, completion: nil)
        //        }
    }
    
    
}

extension GetAllFilesController : MsgFromAndroid{
    func sentIphoneStorageAgainToAndroid() {
        Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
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
        print("storage from android \(data)")
        self.androidIncommingData = data
    }
}

extension GetAllFilesController {
    func getAllContects(){
        DispatchQueue.global(qos: .userInitiated).async {
            let contactStore = CNContactStore()
            var contacts = [CNContact]()
            let keys = [
                CNContactFormatter.descriptorForRequiredKeys(for: .fullName),
                CNContactPhoneNumbersKey,
                CNContactEmailAddressesKey
            ] as [Any]
            let request = CNContactFetchRequest(keysToFetch: keys as! [CNKeyDescriptor])
            do {
                try contactStore.enumerateContacts(with: request){
                    (contact, stop) in
                    
                    for phoneNumber in contact.phoneNumbers {
                        let lo = contact.phoneNumbers
                        if let number = phoneNumber.value as? CNPhoneNumber, let label = phoneNumber.label {
                            let localizedLabel = CNLabeledValue<CNPhoneNumber>.localizedString(forLabel: label)
                            print("\(contact.givenName) \(contact.familyName) tel:\(localizedLabel) -- \(number.stringValue), email: \(contact.emailAddresses)")
                            break
                        }
                    }
                }
            }
            catch {
                print("unable to fetch contacts")
            }
            
        }
        
    }
}

// this is for the ui views
extension GetAllFilesController{
    
    func makeCurveOfViews(buttonCurve:Float ,cornerRadius:Float,borderWidth:Float){
        buttonSent.layer.cornerRadius = CGFloat(buttonCurve)
        imageView.layer.cornerRadius = CGFloat(cornerRadius)
        imageView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        imageView.layer.borderWidth = CGFloat(borderWidth)
        
        videosView.layer.cornerRadius = CGFloat(cornerRadius)
        videosView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        videosView.layer.borderWidth = CGFloat(borderWidth)
        
        documentViews.layer.cornerRadius = CGFloat(cornerRadius)
        documentViews.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        documentViews.layer.borderWidth = CGFloat(borderWidth)
        
        
    }
    
    func setFontSizeMultiScreen() {
        // iphone 5s,SE screen width 320
        if (self.view.frame.width == 320) {
            makeCurveOfViews(buttonCurve: 10,cornerRadius: 12,borderWidth: 4)
            toolbarSubTitle.font = UIFont(name: toolbarSubTitle.font.fontName, size: 12)
            toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 20)
            fourSelectedText.font = UIFont(name: fourSelectedText.font.fontName, size: 18)
            
            imageText.font = UIFont(name: imageText.font.fontName, size: 16)
            videoText.font = UIFont(name: videoText.font.fontName, size: 16)
            documnetText.font = UIFont(name: documnetText.font.fontName, size: 16)
            
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 12)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 12)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 12)
            
            
            
            buttonSent.titleLabel?.font = buttonSent.titleLabel?.font.withSize(14)
            
        }
        // iphone 6,6s,7,etc width 375 390 iphone 12
        else if (self.view.frame.width == 375 || self.view.frame.width == 390) {
            makeCurveOfViews(buttonCurve: 10,cornerRadius: 12,borderWidth: 4)
            toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 20)
            
            toolbarSubTitle.font = UIFont(name: toolbarSubTitle.font.fontName, size: 12)
            
            fourSelectedText.font = UIFont(name: fourSelectedText.font.fontName, size: 18)
            
            imageText.font = UIFont(name: imageText.font.fontName, size: 16)
            videoText.font = UIFont(name: videoText.font.fontName, size: 16)
            documnetText.font = UIFont(name: documnetText.font.fontName, size: 16)
            
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 12)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 12)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 12)
            
            
            buttonSent.titleLabel?.font = buttonSent.titleLabel?.font.withSize(14)
        }
        // iphone 7 plus, 8 plus, xs max,etc width 414
        else if (self.view.frame.width == 414 || self.view.frame.width == 428 || self.view.frame.width == 476) {
            makeCurveOfViews(buttonCurve: 10,cornerRadius: 12,borderWidth: 4)
            toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 22)
            toolbarSubTitle.font = UIFont(name: toolbarSubTitle.font.fontName, size: 14)
            
            fourSelectedText.font = UIFont(name: fourSelectedText.font.fontName, size: 20)
            
            imageText.font = UIFont(name: imageText.font.fontName, size: 18)
            videoText.font = UIFont(name: videoText.font.fontName, size: 18)
            documnetText.font = UIFont(name: documnetText.font.fontName, size: 18)
            
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 14)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 14)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 14)
            
            buttonSent.titleLabel?.font = buttonSent.titleLabel?.font.withSize(16)
            
        }
        // ipad pro 12.9
        else if (self.view.frame.width == 1024) {
            makeCurveOfViews(buttonCurve: 20,cornerRadius: 28,borderWidth: 10)
            toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 30)
            toolbarSubTitle.font = UIFont(name: toolbarSubTitle.font.fontName, size: 22)
            fourSelectedText.font = UIFont(name: fourSelectedText.font.fontName, size: 28)
            
            imageText.font = UIFont(name: imageText.font.fontName, size: 24)
            videoText.font = UIFont(name: videoText.font.fontName, size: 24)
            documnetText.font = UIFont(name: documnetText.font.fontName, size: 24)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 20)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 20)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 20)
            
            buttonSent.titleLabel?.font = buttonSent.titleLabel?.font.withSize(22)
        }
        // ipad pro 10.5
        else if (self.view.frame.width == 834 || self.view.frame.width == 820 ||
                 self.view.frame.width == 810) {
            makeCurveOfViews(buttonCurve: 20,cornerRadius: 28,borderWidth: 10)
            toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 28)
            
            toolbarSubTitle.font = UIFont(name: toolbarSubTitle.font.fontName, size: 20)
            
            fourSelectedText.font = UIFont(name: fourSelectedText.font.fontName, size: 26)
            
            imageText.font = UIFont(name: imageText.font.fontName, size: 22)
            videoText.font = UIFont(name: videoText.font.fontName, size: 22)
            documnetText.font = UIFont(name: documnetText.font.fontName, size: 22)
            
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 18)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 18)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 18)
            
            buttonSent.titleLabel?.font = buttonSent.titleLabel?.font.withSize(20)
        }
        // ipad pro 9.7 , ipad air 2, ipad mini 4
        else if (self.view.frame.width == 768) {
            makeCurveOfViews(buttonCurve: 18,cornerRadius: 14,borderWidth: 8)
            toolbarHeading.font = UIFont(name: toolbarHeading.font.fontName, size: 28)
            toolbarSubTitle.font = UIFont(name: toolbarSubTitle.font.fontName, size: 20)
            
            fourSelectedText.font = UIFont(name: fourSelectedText.font.fontName, size: 26)
            
            imageText.font = UIFont(name: imageText.font.fontName, size: 22)
            videoText.font = UIFont(name: videoText.font.fontName, size: 22)
            documnetText.font = UIFont(name: documnetText.font.fontName, size: 22)
            
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 18)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 18)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 18)
            
            buttonSent.titleLabel?.font = buttonSent.titleLabel?.font.withSize(20)
        }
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

extension URL {
    var attributes: [FileAttributeKey : Any]? {
        do {
            return try FileManager.default.attributesOfItem(atPath: path)
        } catch let error as NSError {
            print("FileAttribute error: \(error)")
        }
        return nil
    }
    
    var fileSize: UInt64 {
        return attributes?[.size] as? UInt64 ?? UInt64(0)
    }
    
    var fileSizeString: String {
        return ByteCountFormatter.string(fromByteCount: Int64(fileSize), countStyle: .file)
    }
    
    var creationDate: Date? {
        return attributes?[.creationDate] as? Date
    }
}

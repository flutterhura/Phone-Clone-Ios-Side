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
import MediaPlayer

class GetAllFilesController: UIViewController, UIDocumentPickerDelegate {
    
    @IBOutlet weak var buttonSent: UIButton!
    @IBOutlet weak var imageView: UIView!
    @IBOutlet weak var videosView: UIView!
    @IBOutlet weak var documentViews: UIView!
    @IBOutlet weak var audioView: UIView!
    @IBOutlet weak var contectsView: UIView!
    
    @IBOutlet weak var toolbarSubTitle: UILabel!
    @IBOutlet weak var toolbarHeading: UILabel!
    @IBOutlet weak var fourSelectedText: UILabel!
    @IBOutlet weak var imageText: UILabel!
    @IBOutlet weak var videoText: UILabel!
    @IBOutlet weak var documnetText: UILabel!
    @IBOutlet weak var audioText: UILabel!
    @IBOutlet weak var contactText: UILabel!
    
    @IBOutlet weak var imageSizeText: UILabel!
    @IBOutlet weak var videoSizeText: UILabel!
    @IBOutlet weak var documentSizeText: UILabel!
    @IBOutlet weak var audioSizeText: UILabel!
    @IBOutlet weak var contactSizeText: UILabel!
    @IBOutlet weak var audioCheckBox: UIButton!
    @IBOutlet weak var contactsCheckBox: UIButton!
    @IBOutlet weak var documentCheckBox: UIButton!
    
    var indicator: UIActivityIndicatorView? , imageIndicator : UIActivityIndicatorView?
    var images = [UIImage]()
    
    var ImageUrl : Array<URL>?
    
    var VideosUrl : Array<URL>?
    var DocumnetList : Array<FileDetailsModel>?
    
    var AudioList : Array<FileDetailsModel>?
    
    var ContactList : Array<FileDetailsModel>?
    var documnetPathArray : Array<URL>?
    
    @IBOutlet weak var loadingAnimationView: AnimationView!
    @IBOutlet weak var contactMainView: UIView!
    @IBOutlet weak var selectedAllCheckBox: UIButton!
    @IBOutlet weak var imageCheckBox: UIButton!
    @IBOutlet weak var videoCheckBox: UIButton!
    
    var position:Int?
    // size of all the data in the variable
    var totalDataInBytes :Int64 = 0
    var imagesDataInBytes :Int32 = 0
    var videoDataInBytes :Int32 = 0
    var documentsDataInBytes :Int32 = 0
    
    var audiosDataInBytes :Int32 = 0
    
    
    var imagesRetrived:Bool = false , videoRetrive:Bool = false
    @IBOutlet weak var audioUiView: UIView!
    
    
    var androidIncommingData: Int64 = 0
    override func viewDidLoad() {
        super.viewDidLoad()
        print("android in comming Data \(self.androidIncommingData)")
        buttonSent.isEnabled = false
        setFontSizeMultiScreen()
        self.contactMainView.isHidden = true
        self.audioUiView.isHidden = true
        Comunicator.shared.MsgDelegate = self
        OperationQueue().addOperation {
            self.getPhotos()
        }
        
        
    }
    
    @IBAction func NextScreen(_ sender: UIButton) {
        print("in the next screeen")
        performSegue(withIdentifier: "filePickingToSending", sender: self)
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
    @IBAction func ArrowGoBack(_ sender: UIButton) {
        dismiss(animated: true)
    }
    @IBAction func documnetsUploadButton(_ sender: UIButton) {
        selectFiles()
        
    }
    @IBAction func checkBoxSelected(_ sender: UIButton) {
        
        if sender.isSelected {
            sender.isSelected=false
            contactsCheckBox.isSelected=false
            imageCheckBox.isSelected=false
            videoCheckBox.isSelected=false
            documentCheckBox.isSelected=false
            audioCheckBox.isSelected=false
        }else{
            sender.isSelected=true
            contactsCheckBox.isSelected=true
            imageCheckBox.isSelected=true
            videoCheckBox.isSelected=true
            documentCheckBox.isSelected=true
            audioCheckBox.isSelected=true
        }
        
    }
    @IBAction func checkBoxImage(_ sender: UIButton) {
        if sender.isSelected {
            sender.isSelected=false
            selectedAllCheckBox.isSelected=false
        }else{
            sender.isSelected=true
            if (videoCheckBox.isSelected && documentCheckBox.isSelected && audioCheckBox.isSelected && contactsCheckBox.isSelected){
                selectedAllCheckBox.isSelected=true
            }
        }
    }
    
    @IBAction func chekBoxVideo(_ sender: UIButton) {
        if sender.isSelected {
            sender.isSelected = false
            selectedAllCheckBox.isSelected = false
        }else{
            sender.isSelected=true
            if (imageCheckBox.isSelected && documentCheckBox.isSelected && audioCheckBox.isSelected && contactsCheckBox.isSelected){
                selectedAllCheckBox.isSelected=true
            }
        }
    }
    
    @IBAction func checkBoxDocument(_ sender: UIButton) {
        if sender.isSelected {
            sender.isSelected=false
            selectedAllCheckBox.isSelected=false
        }else{
            sender.isSelected=true
            if (videoCheckBox.isSelected && imageCheckBox.isSelected && audioCheckBox.isSelected && contactsCheckBox.isSelected){
                selectedAllCheckBox.isSelected=true
            }
        }
    }
    
    @IBAction func checkBoxAudio(_ sender: UIButton) {
        if sender.isSelected {
            sender.isSelected=false
            selectedAllCheckBox.isSelected=false
        }else{
            sender.isSelected=true
            if (videoCheckBox.isSelected && documentCheckBox.isSelected && imageCheckBox.isSelected && contactsCheckBox.isSelected){
                selectedAllCheckBox.isSelected=true
            }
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
    @IBAction func checkBoxContacts(_ sender: UIButton) {
        if sender.isSelected {
            sender.isSelected=false
            selectedAllCheckBox.isSelected=false
        }else{
            sender.isSelected=true
            if (videoCheckBox.isSelected && documentCheckBox.isSelected && audioCheckBox.isSelected && imageCheckBox.isSelected){
                selectedAllCheckBox.isSelected=true
            }
        }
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
                let resources = try url.resourceValues(forKeys:[.fileSizeKey])
                let name: NSString=url.lastPathComponent as! NSString
                let fileSize = resources.fileSize!
                let pathExtention = name.pathExtension
                self.documentsDataInBytes = self.documentsDataInBytes + Int32(fileSize)
                self.DocumnetList?.append(FileDetailsModel(FileName: name as String, FilePath: url, FileSize: fileSize, FileType: pathExtention))
                self.documnetPathArray?.append(url)
                self.documentSizeText.text = Utils.bytesToMbs(bytes: Int64(self.documentsDataInBytes))
                print ("picker size \(self.DocumnetList?.count)")
                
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
        if (segue.identifier == "filePickingToSending") {
            let sentFile = segue.destination as! SendingFilesToAndroid
            
            sentFile.ImagesUrl = self.ImageUrl
            sentFile.VideosUrl = self.VideosUrl
            sentFile.totalDataInBytes = self.totalDataInBytes
            sentFile.imagesDataInBytes = self.imagesDataInBytes
            sentFile.videoDataInBytes = self.videoDataInBytes
            sentFile.documentsDataInBytes = self.documentsDataInBytes
            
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
        if nil == self.ImageUrl {
            self.ImageUrl = [URL]()       // << create if needed !!
        }
        PHPhotoLibrary.requestAuthorization { (status) in
            switch status {
            case .authorized:
                print("You Are Authrized To Access")
                let fetchOptions = PHFetchOptions()
                let allPhotos = PHAsset.fetchAssets(with: .image, options: fetchOptions)
                if allPhotos.count > 0 {
                    
                    DispatchQueue.main.async {
                        self.LoadLottieAnimation(play: true)
                    }
                    for i in 0..<allPhotos.count {
                        print("i = \(i) al \(allPhotos.count)")
                        let asset = allPhotos.object(at: i)
                        asset.requestContentEditingInput(with: PHContentEditingInputRequestOptions()) { (input, _) in
                            let url = input?.fullSizeImageURL
                            countData += 1
                            self.ImageUrl?.append(url!)
                            self.imagesDataInBytes = self.imagesDataInBytes + Int32((url?.fileSize)!)
                            if self.ImageUrl?.count == allPhotos.count  {
                                print("count \(countData) and arry size \(allPhotos.count)")
                                DispatchQueue.main.async {
                                    self.totalDataInBytes = self.totalDataInBytes + Int64(self.imagesDataInBytes)
                                    
                                    self.LoadLottieAnimation(play: false)
                                    self.imageSizeText.text = Utils.bytesToMbs(bytes: Int64(self.imagesDataInBytes))
                                    self.imagesRetrived = true
                                    self.imageCheckBox.isSelected = true
                                    print("imagesRetrived is true")
                                    
                                }
                                
                                self.fetchAllVideos()
                            }
                            print("Found number of:  \(countData) images")
                        }
                    }
                    
                }else{
                    self.fetchAllVideos()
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
        OperationQueue().addOperation {
            
            if nil == self.VideosUrl{
                self.VideosUrl = [URL]()
            }
            let fetchOptions = PHFetchOptions()
            fetchOptions.predicate = NSPredicate(format: "mediaType = %d ", PHAssetMediaType.video.rawValue )
            
            let allVideo = PHAsset.fetchAssets(with: .video, options: fetchOptions)
            
            if allVideo.count > 0 {
                DispatchQueue.main.async {
                    
                    self.LoadLottieAnimation(play: true)
                }
                var check = 0
                allVideo.enumerateObjects { (asset, index, bool) in
                    print("bool \(asset) index \(index)")
                    let assesChech = asset.requestContentEditingInput(with: PHContentEditingInputRequestOptions(), completionHandler: { (contentEditingInput, dictInfo) in
                        print("check  = \(check) info = \(dictInfo)")
                        check += 1
                        let strURL = (contentEditingInput!.audiovisualAsset as? AVURLAsset)?.url.absoluteString
                        
                        let url = URL(string: strURL!)
                        self.videoDataInBytes = self.videoDataInBytes + Int32((url?.fileSize)!)
                        self.VideosUrl?.append(url!)
                        print("video url \(self.VideosUrl?.count)")
                        if allVideo.count == self.VideosUrl?.count {
                            print("index \(index) completed \(self.VideosUrl?.count)")
                            DispatchQueue.main.async {
                                self.videoCheckBox.isSelected = true
                                self.totalDataInBytes = self.totalDataInBytes + Int64(self.videoDataInBytes)
                                
                                self.LoadLottieAnimation(play: false)
                                self.videoSizeText.text = Utils.bytesToMbs(bytes: Int64(self.videoDataInBytes))
                                self.videoRetrive = true
                                if self.imagesRetrived && self.videoRetrive {
                                    self.buttonSent.isEnabled = true
                                    OperationQueue().addOperation {
                                        print("msg sent to android")
                                        Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
                                    }
                                }
                            }
                        }
                        
                        
                        
                    })
                    print("videos completed \(assesChech)")
                }
                
            }else{
                self.videoRetrive = true
                if self.imagesRetrived && self.videoRetrive {
                    OperationQueue().addOperation {
                        print("msg sent to android")
                        Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: self.totalDataInBytes)
                    }
                    
                    //                                if self.totalDataInBytes < self.androidIncommingData{}
                    //                                else{}
                }
            }
        }
        
        
    }
}


extension GetAllFilesController : ConnectionProtocol {
    func failed(host: String, port: Int) {
        
    }
    
    func connected() {
        OperationQueue().addOperation {
            Comunicator.shared.sentIphoneSize(type: Constants.totalStorageOfIos, size: Int64(self.totalDataInBytes))
        }
    }
    
    func disconnected() {
        
    }
    
    
}



extension GetAllFilesController : MsgFromAndroid{
    func FileRecivingSocketFromAndroid(host: String, port: Int32) {
        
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
        
        audioView.layer.cornerRadius = CGFloat(cornerRadius)
        audioView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        audioView.layer.borderWidth = CGFloat(borderWidth)
        
        contectsView.layer.cornerRadius = CGFloat(cornerRadius)
        contectsView.layer.borderColor = hexStringToUIColor(hex: "#F2F5FB").cgColor
        contectsView.layer.borderWidth = CGFloat(borderWidth)
        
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
            audioText.font = UIFont(name: audioText.font.fontName, size: 16)
            contactText.font = UIFont(name: contactText.font.fontName, size: 16)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 12)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 12)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 12)
            audioSizeText.font = UIFont(name: audioSizeText.font.fontName, size: 12)
            contactSizeText.font = UIFont(name: contactSizeText.font.fontName, size: 12)
            
            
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
            audioText.font = UIFont(name: audioText.font.fontName, size: 16)
            contactText.font = UIFont(name: contactText.font.fontName, size: 16)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 12)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 12)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 12)
            audioSizeText.font = UIFont(name: audioSizeText.font.fontName, size: 12)
            contactSizeText.font = UIFont(name: contactSizeText.font.fontName, size: 12)
            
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
            audioText.font = UIFont(name: audioText.font.fontName, size: 18)
            contactText.font = UIFont(name: contactText.font.fontName, size: 18)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 14)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 14)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 14)
            audioSizeText.font = UIFont(name: audioSizeText.font.fontName, size: 14)
            contactSizeText.font = UIFont(name: contactSizeText.font.fontName, size: 14)
            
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
            audioText.font = UIFont(name: audioText.font.fontName, size: 24)
            contactText.font = UIFont(name: contactText.font.fontName, size: 24)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 20)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 20)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 20)
            audioSizeText.font = UIFont(name: audioSizeText.font.fontName, size: 20)
            contactSizeText.font = UIFont(name: contactSizeText.font.fontName, size: 20)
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
            audioText.font = UIFont(name: audioText.font.fontName, size: 22)
            contactText.font = UIFont(name: contactText.font.fontName, size: 22)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 18)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 18)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 18)
            audioSizeText.font = UIFont(name: audioSizeText.font.fontName, size: 18)
            contactSizeText.font = UIFont(name: contactSizeText.font.fontName, size: 18)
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
            audioText.font = UIFont(name: audioText.font.fontName, size: 22)
            contactText.font = UIFont(name: contactText.font.fontName, size: 22)
            
            imageSizeText.font = UIFont(name: imageSizeText.font.fontName, size: 18)
            videoSizeText.font = UIFont(name: videoSizeText.font.fontName, size: 18)
            documentSizeText.font = UIFont(name: documentSizeText.font.fontName, size: 18)
            audioSizeText.font = UIFont(name: audioSizeText.font.fontName, size: 18)
            contactSizeText.font = UIFont(name: contactSizeText.font.fontName, size: 18)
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

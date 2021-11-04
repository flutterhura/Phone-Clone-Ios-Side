//
//  DoneController.swift
//  Phone Clone Ios
//
//  Created by Hura Technologies on 29/10/2021.
//

import UIKit

class DoneController: UIViewController {

    @IBOutlet weak var doneButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        doneButton.layer.cornerRadius = 8
    
    }
    
    @IBAction func GoToMainScrenn(_ sender: Any) {
        self.performSegue(withIdentifier: "doneToMainScreen", sender: self)
    }
}

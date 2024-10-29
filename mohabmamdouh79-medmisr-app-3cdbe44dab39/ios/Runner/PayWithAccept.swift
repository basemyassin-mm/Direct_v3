 //
 //  PayWithAccept.swift
 //  Runner
 //
 //  Created by MedMisr on 6/2/20.
 //

 import UIKit
 import AcceptSDK

 class PayWithAccept: UIViewController , AcceptSDKDelegate {
     let KEY: String?
     let LANGUAGE: String?

     let accept = AcceptSDK()

     init(KEY: String? , LANGUAGE: String?) {
         self.KEY = KEY
         self.LANGUAGE = LANGUAGE
         super.init(nibName: nil, bundle: nil)

     }

     required init?(coder: NSCoder) {
         fatalError("init(coder:) has not been implemented")
     }


     let bData = [  "apartment": "803",
                    "email": "claudette09@exa.com",
                    "floor": "42",
                    "first_name": "Clifford",
                    "street": "Ethan Land",
                    "building": "8028",
                    "phone_number": "+86(8)9135210487",
                    "shipping_method": "PKG",
                    "postal_code": "01898",
                    "city": "Jaskolskiburgh",
                    "country": "CR",
                    "last_name": "Nicolas",
                    "state": "Utah"
     ]
     override func viewDidLoad() {
         super.viewDidLoad()
         accept.delegate = self
         do {
             try self.accept.presentPayVC(vC: self, paymentKey: self.KEY ?? "", saveCardDefault: true, showSaveCard: true, showAlerts: true, buttonsColor: UIColor.red , isEnglish: LANGUAGE == "en" ? true : false)
             } catch AcceptSDKError.MissingArgumentError(let errorMessage) {
                 print(errorMessage)
             }  catch let error {
                 print(error.localizedDescription)
             }


     }




     // Place your billing data here


 //
 //    @IBAction func btnTapped(_ sender: AnyObject) {
 //
 //    }
 //
 //    @IBAction func btn2Tapped(_ sender: UIButton) {
 //        do {
 //            try accept.presentPayVC(vC: self, billingData: bData, paymentKey: KEY, saveCardDefault: true, showSaveCard: false, showAlerts: true, buttonsColor: UIColor.blue)
 //        } catch AcceptSDKError.MissingArgumentError(let errorMessage) {
 //            print(errorMessage)
 //        }  catch let error {
 //            print(error.localizedDescription)
 //        }
 //    }
 //    @IBAction func btn3Tapped(_ sender: UIButton) {
 //        // Pass the correct token and maskedPanNumber here
 //        do {
 //            try accept.presentPayVC(vC: self, billingData: bData, paymentKey: KEY,  saveCardDefault: true, showSaveCard: false, showAlerts: true, token: "123", maskedPanNumber: "xxxx-xxxx-xxxx-1234", buttonsColor: UIColor.brown)
 //        } catch AcceptSDKError.MissingArgumentError(let errorMessage) {
 //            print(errorMessage)
 //        } catch let error {
 //            print(error.localizedDescription)
 //        }
 //    }
     override func didReceiveMemoryWarning() {
         super.didReceiveMemoryWarning()
         // Dispose of any resources that can be recreated.
     }


     public func userDidCancel() {
         print("\nUser canceled\n")

         self.dismiss(animated: true, completion: nil)


     }

     public func paymentAttemptFailed(_ error: AcceptSDKError, detailedDescription: String) {
         print("\nError == \(detailedDescription)")
         self.dismiss(animated: true, completion: nil)

     }

     public func transactionRejected(_ payData: PayResponse) {
         print("payData == \n\(payData)")
         self.dismiss(animated: true, completion: nil)

     }

     public func transactionAccepted(_ payData: PayResponse) {
         print("payData == \n\(payData)")
         self.dismiss(animated: true, completion: nil)


     }
     public func transactionAccepted(_ payData: PayResponse, savedCardData: SaveCardResponse) {
         print("payDict == \n\(payData)\n")
         print("savedCardData == \n\(savedCardData)\n")
         self.dismiss(animated: true, completion: nil)

     }

     public func userDidCancel3dSecurePayment(_ pendingPayData: PayResponse) {
         print("pendingPayData == \n\(pendingPayData)\n")
         self.dismiss(animated: true, completion: nil)

     }
 }

import UIKit
import Flutter
import GoogleMaps
import AcceptSDK
import Firebase

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate  {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("AIzaSyC1YHpfg2D4oQVMW17XrbnY5Maf9wPZk1o")
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    }
    
//
     let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
     let acceptChannel = FlutterMethodChannel(name: "medmisr.flutter.accept/pay",
                                               binaryMessenger: controller.binaryMessenger)
     acceptChannel.setMethodCallHandler({
      [weak self]  (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
       // Note: this method is invoked on the UI thread.

         guard call.method == "pay" else {
           result(FlutterMethodNotImplemented)
           return
         }
         let args = call.arguments as? Dictionary<String, Any>
         let paymentKey = args?["paymentKey"] as! String
         let language = args?["lang"] as! String

         if ( self?.window?.rootViewController is UINavigationController) {
             ( self?.window?.rootViewController as! UINavigationController).pushViewController(PayWithAccept(KEY: paymentKey , LANGUAGE: language),animated:true)
             } else {
             let navigationController:UINavigationController! = UINavigationController(rootViewController:PayWithAccept(KEY: paymentKey , LANGUAGE: language))
             self?.window?.rootViewController?.present(navigationController, animated:true, completion:nil)
             }

     })
//
      FirebaseApp.configure()
    GeneratedPluginRegistrant.register(with: self)
     
    
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
//    func showFlutter() {
//      let flutterViewController = PayWithAccept()
//        if (self.window?.rootViewController is UINavigationController) {
//            (self.window?.rootViewController as! UINavigationController).pushViewController(PayWithAccept(),animated:true)
//        } else {
//            let navigationController:UINavigationController! = UINavigationController(rootViewController:PayWithAccept())
//            self.window?.rootViewController?;present(navigationController, animated:true, completion:nil)
//        }
//    }
     private func receiveBatteryLevel(result: FlutterResult) {
       let device = UIDevice.current
       device.isBatteryMonitoringEnabled = true
       if device.batteryState == UIDevice.BatteryState.unknown {
         result(FlutterError(code: "UNAVAILABLE",
                             message: "Battery info unavailable",
                             details: nil))
       } else {
         result(Int(device.batteryLevel * 100))
       }
     }
    
   
}

package com.medmisr.direct
import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.GeneratedPluginRegistrant
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.Result

//import com.paymob.acceptsdk.IntentConstants
//import com.paymob.acceptsdk.PayActivity
//import com.paymob.acceptsdk.PayActivityIntentKeys
//import com.paymob.acceptsdk.PayResponseKeys
//import com.paymob.acceptsdk.SaveCardResponseKeys
//import com.paymob.acceptsdk.ToastMaker






class MainActivity : FlutterActivity() {
    private val CHANNEL = "medmisr.flutter.accept/pay"

//        override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent) {
//        super.onActivityResult(requestCode, resultCode, data)
//        try {
//            if (data.getExtras() != null) {
//                val extras: Bundle = data.getExtras()!!;
//                if (requestCode == 1) {
//                    if (resultCode == IntentConstants.USER_CANCELED) {
//                    } else if (resultCode == IntentConstants.MISSING_ARGUMENT) {
//                        ToastMaker.displayShortToast(this, "MISSING ARGUMENT");
//                    } else if (resultCode == IntentConstants.TRANSACTION_ERROR) {
//                        ToastMaker.displayShortToast(this, "TRANSACTION ERROR");
//                    } else if (resultCode == IntentConstants.TRANSACTION_REJECTED) {
////                    ToastMaker.displayShortToast(this, "TRANSACTION REJECTED");
//                        ToastMaker.displayShortToast(
//                            this,
//                            extras.getString(PayResponseKeys.DATA_MESSAGE)
//                        );
//
//                    } else if (resultCode == IntentConstants.TRANSACTION_REJECTED_PARSING_ISSUE) {
//                        ToastMaker.displayShortToast(this, "TRANSACTION REJECTED PARSING ISSUE");
//                    } else if (resultCode == IntentConstants.TRANSACTION_SUCCESSFUL) {
//                        ToastMaker.displayShortToast(this, "TRANSACTION SUCCESSFUL");
//                    } else if (resultCode == IntentConstants.TRANSACTION_SUCCESSFUL_PARSING_ISSUE) {
//                        ToastMaker.displayShortToast(this, "TRANSACTION SUCCESSFUL PARSING ISSUE");
//                    } else if (resultCode == IntentConstants.TRANSACTION_SUCCESSFUL_CARD_SAVED) {
//                        ToastMaker.displayShortToast(this, "TRANSACTION SUCCESSFUL CARD SAVED");
//                    } else if (resultCode == IntentConstants.USER_CANCELED_3D_SECURE_VERIFICATION) {
//                        ToastMaker.displayShortToast(this, "CANCELED 3D SECURE VERIFICATION");
//                    } else if (resultCode == IntentConstants.USER_CANCELED_3D_SECURE_VERIFICATION_PARSING_ISSUE) {
//                        ToastMaker.displayShortToast(
//                            this,
//                            "USER CANCELED 3D SECURE VERIFICATION PARSING ISSUE"
//                        );
//                    }
//                } else {
//                }
//            }
//        }catch (e:Exception){}
//        }
//
//    override fun onCreate(savedInstanceState: Bundle?) {
//        super.onCreate(savedInstanceState)
//         this.flutterEngine?.let { GeneratedPluginRegistrant.registerWith(it) }
//        MethodChannel(flutterEngine?.dartExecutor?.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
//            if (call.method == "pay") {
//                var paymentKey:String? = call.argument<String>("paymentKey")
//                var language:String? = call.argument<String>("lang")
//                pay(this, paymentKey, language)
//            } else {
//                result.notImplemented()
//            }
//        }
//    }
}

//
//private fun pay(activity: Activity, paymentKey: String?, language: String?) {
//
//    val pay_intent = Intent(activity, PayActivity::class.java)
//
//    pay_intent.putExtra(PayActivityIntentKeys.FIRST_NAME, "first_name");
//    pay_intent.putExtra(PayActivityIntentKeys.LAST_NAME, "last_name");
//    pay_intent.putExtra(PayActivityIntentKeys.BUILDING, "1");
//    pay_intent.putExtra(PayActivityIntentKeys.FLOOR, "1");
//    pay_intent.putExtra(PayActivityIntentKeys.APARTMENT, "1");
//    pay_intent.putExtra(PayActivityIntentKeys.CITY, "Delhi");
//    pay_intent.putExtra(PayActivityIntentKeys.STATE, "Delhi");
//    pay_intent.putExtra(PayActivityIntentKeys.COUNTRY, "India");
//    pay_intent.putExtra(PayActivityIntentKeys.EMAIL, "email@gmail.com");
//    pay_intent.putExtra(PayActivityIntentKeys.PHONE_NUMBER, "2345678");
//    pay_intent.putExtra(PayActivityIntentKeys.POSTAL_CODE, "1234");
//
//    pay_intent.putExtra(PayActivityIntentKeys.PAYMENT_KEY, paymentKey)
//    pay_intent.putExtra(PayActivityIntentKeys.THREE_D_SECURE_ACTIVITY_TITLE, "Verification")
//    pay_intent.putExtra(PayActivityIntentKeys.SAVE_CARD_DEFAULT, false)
//    pay_intent.putExtra(PayActivityIntentKeys.SHOW_SAVE_CARD, false)
//    pay_intent.putExtra(PayActivityIntentKeys.THEME_COLOR, 0x8033B5E5);
//
//
//    pay_intent.putExtra(PayActivityIntentKeys.SAVE_CARD_DEFAULT, true)
//
//    // this key is used to display the savecard checkbox.
//
//    // this key is used to display the savecard checkbox.
//    pay_intent.putExtra(PayActivityIntentKeys.SHOW_SAVE_CARD, true)
//
//    //this key is used to set the theme color(Actionbar, statusBar, button).
//
//    //this key is used to set the theme color(Actionbar, statusBar, button).
//
//    // this key is to wether display the Actionbar or not.
//
//    // this key is to wether display the Actionbar or not.
//    pay_intent.putExtra("ActionBar", true)
//
//    // this key is used to define the language. takes for ex ("ar", "en") as inputs.
//
//    // this key is used to define the language. takes for ex ("ar", "en") as inputs.
//    pay_intent.putExtra("language", "ar")
//
//
//
//
//
//
//    activity.startActivityForResult(pay_intent, 1)
////    val secure_intent = Intent(activity, ThreeDSecureWebViewActivty::class.java)
////    secure_intent.putExtra("ActionBar", true)
//}





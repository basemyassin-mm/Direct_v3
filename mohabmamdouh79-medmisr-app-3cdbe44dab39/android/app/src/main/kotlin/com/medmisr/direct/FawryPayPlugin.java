package com.medmisr.direct;//package com.medmisr.direct;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.util.Log;
import android.content.Intent;



import com.paymob.acceptsdk.PayActivity;
import com.paymob.acceptsdk.PayActivityIntentKeys;
import com.paymob.acceptsdk.PayResponseKeys;
import com.paymob.acceptsdk.SaveCardResponseKeys;
import com.paymob.acceptsdk.ToastMaker;


import android.os.Bundle;
import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;

import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;



import java.util.Map;


import io.flutter.plugin.common.PluginRegistry.Registrar;


import com.google.android.gms.common.GooglePlayServicesNotAvailableException;
import com.google.android.gms.common.GooglePlayServicesRepairableException;
import com.google.android.gms.common.GooglePlayServicesUtil;
import com.google.android.gms.security.ProviderInstaller;

import java.math.BigInteger;
import java.security.SecureRandom;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;
import java.util.UUID;
import java.util.*;


public class FawryPayPlugin implements MethodCallHandler {


    Activity activity;
    public FawryPayPlugin(Registrar registrar) {
        activity = registrar.activity();
        if (activity == null)
        {
       //     result.error("UNAVAILABLE", "It cannot open the browser without foreground activity", null);
        //    return 0;
        }

//        FawrySdk.init(FawrySdk.Styles.STYLE2);
//
//        updateAndroidSecurityProvider(registrar.activity());

    }

    public static void registerWith(Registrar registrar) {
        final MethodChannel channel = new MethodChannel(registrar.messenger(), "medmisr.flutter.accept/pay");
        channel.setMethodCallHandler(new FawryPayPlugin(registrar));
    }

    @Override
    public void onMethodCall(MethodCall call, Result result) {
        switch (call.method) {
            case "pay":
                pay(call, result);
                break;
            default:
                result.notImplemented();
                break;
        }
    }

//    private void handleLogEvent(MethodCall call, Result result) {
//        @SuppressWarnings("unchecked")
//        Map<String, Object> arguments = (Map<String, Object>) call.arguments;
//        final String eventName = (String) arguments.get("name");
//
//        @SuppressWarnings("unchecked") final Bundle parameterBundle =
//                createBundleFromMap((Map<String, Object>) arguments.get("parameters"));
//        logger.logEvent(eventName, parameterBundle);
//        result.success(null);
//    }


//    private void payFawry(MethodCall call , MethodChannel.Result result ) {
//        @SuppressWarnings("unchecked")
//        Map<String, Object> arguments = (Map<String, Object>) call.arguments;
//        final String amount = (String) arguments.get("amount");
//        final String language = (String) arguments.get("language");
//
//        initPaymentSDK(activity , amount , language);
//        FawrySdk.startPaymentActivity(activity);
//        result.success("payment");
//    }

    private void pay(MethodCall call , MethodChannel.Result result ) {
        @SuppressWarnings("unchecked")
        Map<String, Object> arguments = (Map<String, Object>) call.arguments;
        final double paymentKey = (String) arguments.get("paymentKey");
        final String language = (String) arguments.get("language");

        Intent pay_intent = new Intent(activity, PayActivity.class);
        pay_intent.putExtra(PayActivityIntentKeys.PAYMENT_KEY, paymentKey);
        pay_intent.putExtra(PayActivityIntentKeys.THREE_D_SECURE_ACTIVITY_TITLE,
                "Verification");
// replace this with your actual card token
        pay_intent.putExtra(PayActivityIntentKeys.TOKEN, "token");
        pay_intent.putExtra(PayActivityIntentKeys.SAVE_CARD_DEFAULT, false);
        pay_intent.putExtra(PayActivityIntentKeys.SHOW_SAVE_CARD, false);
        activity.startActivityForResult(pay_intent, 1);

    }



//    private void updateAndroidSecurityProvider(Activity callingActivity) {
//        try {
//            ProviderInstaller.installIfNeeded(callingActivity);
//        } catch (GooglePlayServicesRepairableException e) {
////             Thrown when Google Play Services is not installed, up-to-date, or enabled
////             Show dialog to allow users to install, update, or otherwise enable Google Play services.
//            GooglePlayServicesUtil.getErrorDialog(e.getConnectionStatusCode(), callingActivity, 0);
//        } catch (GooglePlayServicesNotAvailableException e) {
//            Log.e("SecurityException", "Google Play Services not available.");
//        }
//    }


//    public void initPaymentSDK(Activity callingActivity , String amount , String language) {
//        List<PayableItem> items = new ArrayList<>();
//
//        Item item = new Item();
//        item.setPrice(amount);
//        item.setDescription("test2");
//        item.setQty("1");
//        item.setSku("1");
//        items.add(item);
//
//        FawryPluginAppClass.enableLogging = false;
//
//        String merchantID = "1tSa6uxz2nT90C1y7vhekg==";
//        String serverUrl  = "https://atfawry.fawrystaging.com";
//        String merchantRefNumber = randomAlphaNumeric(16);
//        if(language.contains("AR") ) {
//            FawrySdk.initialize(callingActivity, serverUrl, this, merchantID, merchantRefNumber, items, FawrySdk.Language.AR, PAYMENT_PLUGIN_REQUEST, null, new UUID(1, 2));
//        }else{
//            FawrySdk.initialize(callingActivity, serverUrl, this, merchantID, merchantRefNumber, items, FawrySdk.Language.EN, PAYMENT_PLUGIN_REQUEST, null, new UUID(1, 2));
//
//        }
//
//    }
//
//
//
//
//    @Override
//    public void paymentOperationSuccess(String s, Object o) {
//
//        Log.i("0",s + o.toString()+"ncbcjkbsdjbvkjsdbvjksdbvksjbvjksdav");
//    }
//
//    @Override
//    public void paymentOperationFailure(String s, Object o) {
//        Log.i("1",s + o.toString()+"ncbcjkbsdjbvkjsdbvjksdbvksjbvjksdav");
//    }
//
//    private static final String ALPHA_NUMERIC_STRING = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
//
//    public static String randomAlphaNumeric(int count) {
//        StringBuilder builder = new StringBuilder();
//        while (count-- != 0) {
//            int character = (int)(Math.random()*ALPHA_NUMERIC_STRING.length());
//            builder.append(ALPHA_NUMERIC_STRING.charAt(character));
//        }
//        return builder.toString();
//    }


}
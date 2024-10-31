import 'package:directapp/Model/AddressProvider.dart';
import 'package:directapp/Model/AvailableProvidersModel.dart';
import 'package:directapp/Model/LoginActivityModel.dart';
import 'package:directapp/Model/MapModel.dart';
import 'package:directapp/Model/NotificationModel.dart';
import 'package:directapp/Model/PasswordModel.dart';
import 'package:directapp/Model/SearchForServiceModel.dart';
import 'package:directapp/UI/AboutUsPage.dart';
import 'package:directapp/UI/payment/AddAmountPage.dart';
import 'package:directapp/UI/AddPhoneAndVerifyIt.dart';
import 'package:directapp/UI/Address/AddAddressPage.dart';
import 'package:directapp/UI/Address/AddressPage.dart';
import 'package:directapp/UI/AllServicesPage.dart';
import 'package:directapp/UI/ForgetPassword/AddMobile.dart';
import 'package:directapp/UI/ForgetPassword/AddNewPassword.dart';
import 'package:directapp/UI/ForgetPassword/AddSendCodePage.dart';
import 'package:directapp/UI/BlankPage.dart';
import 'package:directapp/UI/Prescription/CategoriesPage.dart';
import 'package:directapp/UI/Prescription/CategoryServiceEditingPage.dart';
import 'package:directapp/UI/Prescription/CheckoutPage.dart';
import 'package:directapp/UI/Prescription/ItemsCheckoutPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/ChronicMedicationPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/ChooseDrugsProviderFromMap.dart';
import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/DrugsCheckoutPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/EditingDrugsPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/DrugsPages/MedicinePage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/RadiologyPage/ChooseRadiologyProviderFromMap.dart';
import 'package:directapp/UI/ServicesCategoriesPages/RadiologyPage/EditingRadiologyPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/RadiologyPage/RadiologyCheckoutPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/RadiologyPage/RadiologyPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/RequestSurgery.dart';
import 'package:directapp/UI/ServicesCategoriesPages/ServicePage/ChooseServicesProviderFromMap.dart';
import 'package:directapp/UI/ServicesCategoriesPages/ServicePage/ServicesCheckoutPage.dart';
import 'package:directapp/UI/ServicesCategoriesPages/ServicePage/ServicesPage.dart';
import 'package:directapp/UI/medical_history/ClaimDetailsPage.dart';
import 'package:directapp/UI/ContactUsPage.dart';
import 'package:directapp/UI/DeliveryPage.dart';
import 'package:directapp/UI/FilterForMapPage.dart';
import 'package:directapp/UI/FinancialHistoryPage.dart';
import 'package:directapp/UI/HomePage.dart';
import 'package:directapp/UI/MapPage.dart';
import 'package:directapp/UI/NotificationPage.dart';
import 'package:directapp/UI/PayWithVisaPage.dart';
import 'package:directapp/UI/ProviderDetailsPage.dart';
import 'package:directapp/UI/ResetPasswordPage.dart';
import 'package:directapp/UI/medical_history/ResultServicePage.dart';
import 'package:directapp/UI/ServiceSearchPage.dart';
import 'package:directapp/UI/UploadServicePage.dart';
import 'package:directapp/UI/UploadeImagesScreen.dart';
import 'package:directapp/UI/LoginScreen.dart';
import 'package:directapp/UI/medical_history/MedicalHistoryPage.dart';
import 'package:directapp/UI/NetworkPage.dart';
import 'package:directapp/UI/SignupPage.dart';
import 'package:directapp/UI/SplashScreenPage.dart';
import 'package:directapp/UTILs/CreditCardHistoryPage.dart';
import 'package:directapp/UTILs/CtegoriesPageModel.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/gestures.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_paymob/flutter_paymob.dart';
import 'package:provider/provider.dart';
import 'UI/EditProfilePage.dart';
import 'UI/PaymentWebviewPage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'UI/Prescription/PatientPendingApprovedPage.dart';
import 'UI/ServicesCategoriesPages/HomeServicesPage.dart';
import 'UI/payment/paymob_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await Firebase.initializeApp();
  FlutterPaymob.instance.initialize(
    apiKey: "ZXlKaGJHY2lPaUpJVXpVeE1pSXNJblI1Y0NJNklrcFhWQ0o5LmV5SmpiR0Z6Y3lJNklrMWxjbU5vWVc1MElpd2ljSEp2Wm1sc1pWOXdheUk2TVRFME1qa3NJbTVoYldVaU9pSXhOek13TXpjd05EQTJMamc1TlRVeU1pSjkuZi1PWkVFOHVRdnBNR0hPcnlyQ1ZTN3gtcE5Lc3FucXplbEppc3A3emJSc2E4bmxoejJjOHg3UnQtYmU5VkY3TnJWYWdhSzB1MnJSelh5SXlSWVJuLVE=",
    integrationID: 21786,
    walletIntegrationId: 48257,
    iFrameID: 245713,
  );
  runApp(
    EasyLocalization(
      supportedLocales: [Locale('en', 'US'), Locale('ar', 'DZ')],
      path: 'resources/lang', // <-- change the path of the translation files
      fallbackLocale: Locale('en', 'US'),
      child: MyApp(),// Start in Arabic
    ),
  );
}

class MyApp extends StatelessWidget {
  ValueNotifier<String> currentScreen = ValueNotifier<String>('SplashScreenPage');

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<PasswordModel>.value(value: PasswordModel()),
        ChangeNotifierProvider<LoginActivityModel>.value(
            value: LoginActivityModel()),
        ChangeNotifierProvider<NotificationModel>.value(
            value: NotificationModel()),
        ChangeNotifierProvider<NotificationModel>.value(
            value: NotificationModel()),
        ChangeNotifierProvider<AddressProvider>.value(value: AddressProvider()),
        ChangeNotifierProvider<AvailableProvidersModel>.value(
            value: AvailableProvidersModel()),
        ChangeNotifierProvider<MapModel>.value(value: MapModel()),
      ],
      child: MaterialApp(
        builder: EasyLoading.init(
          builder: (context, child) {
            EasyLoading.instance
              ..loadingStyle = EasyLoadingStyle.dark
              ..indicatorType = EasyLoadingIndicatorType.fadingCircle
              ..maskType = EasyLoadingMaskType.black;
            currentScreen.addListener(() {
              print('Current screen: ${currentScreen.value}');
            });
            return child!;
          },
        ),
        debugShowCheckedModeBanner: false,
        showSemanticsDebugger: false,
        debugShowMaterialGrid: false,
        title: 'MedMisr Direct',
        localizationsDelegates:context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        theme: ThemeData(
          primarySwatch: Colors.red,
          primaryColorDark: Color.fromRGBO(240, 3, 20, 1.0),
          primaryColor: Color.fromRGBO(240, 3, 20, 1.0),
          fontFamily: 'Cairo',
        ),
        home: SplashScreenPage(),
        routes: {
          '/Splash_Screen_Page': (context) {
            currentScreen.value = 'SplashScreen';
            return SplashScreenPage();
          },
          '/LoginPage': (context) {
            currentScreen.value = 'LoginPage';
            return LoginPage();
          },
          '/SignupPage': (context) {

            currentScreen.value = 'SignupPage';
            return SignupPage();
          },
          '/HomePage': (context) {
            currentScreen.value = '/HomePage';
            return HomePage();
          },
          '/Medical_history_Page': (context) {
            currentScreen.value = '/Medical_history_Page';
            return MedicalHistoryPage();
          },
          '/Financial_history_Page': (context) {
            currentScreen.value = '/Financial_history_Page';
            return FinancialHistoryPage();
          },
          '/About_us_Page': (context) {
            currentScreen.value = '/About_us_Page';
            return AboutUsPage();
          },
          '/Contact_us_Page': (context) {
            currentScreen.value = '/Contact_us_Page';
            return ContactUsPage();
          },
          '/Network_Page': (context) {
            currentScreen.value = '/Network_Page';
            return NetworkPage();
          },
          '/Payment_Webview_Page': (context) {
            currentScreen.value = '/Payment_Webview_Page';
            return PaymentWebviewPage();
          },
          '/UploadeImagesScreen': (context) {
            currentScreen.value = '/UploadeImagesScreen';
            return UploadeImagesScreen();
          },
          '/Edit_Profile_Page': (context) {
            currentScreen.value = '/Edit_Profile_Page';
            return EditProfilePage();
          },
          '/Claim_Details_Page': (context) {
            currentScreen.value = '/Claim_Details_Page';
            return ClaimDetailsPage();
          },
          '/DeliveryPage': (context) {
            currentScreen.value = '/DeliveryPage';
            return DeliveryPage();
          },
          '/BlankPage': (context) {
            currentScreen.value = '/BlankPage';
            return BlankPage();
          },
          '/MapPage': (context) {
            currentScreen.value = '/MapPage';
            return MapPage();
          },
          '/ProviderDetailsPage': (context) {
            currentScreen.value = '/ProviderDetailsPage';
            return ProviderDetailsPage();
          },
          '/FilterForMapPage': (context) {
            currentScreen.value = '/FilterForMapPage';
            return FilterForMapPage();
          },
          '/NotificationPage': (context) {
            currentScreen.value = '/NotificationPage';
            return NotificationPage();
          },
          '/AddSendCodePage': (context) {
            currentScreen.value = '/AddSendCodePage';
            return AddSendCodePage();
          },
          '/AddMobile': (context) {
            currentScreen.value = '/AddMobile';
            return AddMobile();
          },
          '/AddNewPassword': (context) {
            currentScreen.value = '/AddNewPassword';
            return AddNewPassword();
          },
          '/ResetPasswordPage': (context) {
            currentScreen.value = '/ResetPasswordPage';
            return ResetPasswordPage();
          },
          '/ServiceSearchPage': (context) {
            currentScreen.value = '/ServiceSearchPage';
            return ServiceSearchPage();
          },
          '/AddAmountPage': (context) {
            currentScreen.value = '/AddAmountPage';
            return AddAmountPage();
          },
          '/UploadServicePage': (context) {
            currentScreen.value = '/UploadServicePage';
            return UploadServicePage();
          },
          '/ResultServicePage': (context) {
            currentScreen.value = '/ResultServicePage';
            return ResultServicePage();
          },
          '/AllServicesPage': (context) {
            currentScreen.value = '/AllServicesPage';
            return AllServicesPage();
          },
          '/CreditCardHistoryPage': (context) {
            currentScreen.value = '/CreditCardHistoryPage';
            return CreditCardHistoryPage();
          },
          '/PayWithVisaPage': (context) {
            currentScreen.value = '/PayWithVisaPage';
            return PayWithVisaPage();
          },
          '/PatientPendingApprovedPage': (context) {
            currentScreen.value = '/PatientPendingApprovedPage';
            return PatientPendingApprovedPage();
          },
          '/CategoriesPage': (context) {
            currentScreen.value = '/CategoriesPage';
            return CategoriesPage();
          },
          '/CategoryServiceEditingPage': (context) {
            currentScreen.value = '/CategoryServiceEditingPage';
            return CategoryServiceEditingPage();
          },
          '/ItemsCheckoutPage': (context) {
            currentScreen.value = '/ItemsCheckoutPage';
            return ItemsCheckoutPage();
          },
          '/CheckoutPage': (context) {
            currentScreen.value = '/CheckoutPage';
            return CheckoutPage();
          },
          '/HomeServicesPage': (context) {
            currentScreen.value = '/HomeServicesPage';
            return HomeServicesPage();
          },
          '/RequestSurgery': (context) {
            currentScreen.value = '/RequestSurgery';
            return RequestSurgery();
          },
          '/MedicinePage': (context) {
            currentScreen.value = '/MedicinePage';
            return MedicinePage();
          },
          '/ChooseProviderFromMap': (context) {
            currentScreen.value = '/ChooseProviderFromMap';
            return ChooseDrugsProviderFromMap();
          },
          '/EditingDrugsPage': (context) {
            currentScreen.value = '/EditingDrugsPage';
            return EditingDrugsPage();
          },
          '/DrugsCheckoutPage': (context) {
            currentScreen.value = '/DrugsCheckoutPage';
            return DrugsCheckoutPage();
          },
          '/ChooseServicesProviderFromMap': (context) {
            currentScreen.value = '/ChooseServicesProviderFromMap';
            return ChooseServicesProviderFromMap();
          },
          '/ServicesCheckoutPage': (context) {
            currentScreen.value = '/ServicesCheckoutPage';
            return ServicesCheckoutPage();
          },
          '/ServicesPage': (context) {
            currentScreen.value = '/ServicesPage';
            return ServicesPage();
          },
          '/RadiologyPage': (context) {
            currentScreen.value = '/RadiologyPage';
            return RadiologyPage();
          },
          '/EditingRadiologyPage': (context) {
            currentScreen.value = '/EditingRadiologyPage';
            return EditingRadiologyPage();
          },
          '/ChooseRadiologyProviderFromMap': (context) {
            currentScreen.value = '/ChooseRadiologyProviderFromMap';
            return ChooseRadiologyProviderFromMap();
          },
          '/RadiologyCheckoutPage': (context) {
            currentScreen.value = '/RadiologyCheckoutPage';
            return RadiologyCheckoutPage();
          },
          '/ChronicMedicationPage': (context) {
            currentScreen.value = '/ChronicMedicationPage';
            return ChronicMedicationPage();
          },
          '/AddPhoneAndVerifyIt': (context) {
            currentScreen.value = '/AddPhoneAndVerifyIt';
            return AddPhoneAndVerifyIt();
          },
          '/AddressPage': (context) {
            currentScreen.value = '/AddressPage';
            return AddressPage();
          },
          '/AddAddressPage': (context) {
            currentScreen.value = '/AddAddressPage';
            return AddAddressPage();
          },},
      ),
    );
  }
}
